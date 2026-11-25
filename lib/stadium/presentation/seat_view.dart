import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import '../rendering/stadium_palette.dart';

class SeatView extends StatelessWidget {
  const SeatView({super.key, required this.seat});

  final Seat seat;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Hướng nhìn về mặt sân từ vị trí ${seat.id}',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: AspectRatio(
        aspectRatio: 2.2,
        child: CustomPaint(painter: _SeatViewPainter(seat)),
      ),
    ),
  );
}

class _SeatViewPainter extends CustomPainter {
  _SeatViewPainter(this.seat);

  final Seat seat;
  final _paint = Paint()..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    const middle = StadiumGeometry.middle;
    final direction = middle - seat.worldCenter;
    final forward = direction / direction.distance;
    final right = Offset(forward.dy, -forward.dx);
    final row = seat.row.codeUnitAt(0) - 'A'.codeUnitAt(0);
    final eyeHeight =
        24.0 +
        row * 9 +
        switch (seat.section.type) {
          SectionType.vip => 8,
          SectionType.standard => 13,
          SectionType.standing => 0,
        };
    final pitchAngle = math.atan2(eyeHeight, direction.distance) * .7;
    final pitchSin = math.sin(pitchAngle);
    final pitchCos = math.cos(pitchAngle);
    final focal = size.width * .57;

    Offset project(Offset world, [double height = 0]) {
      final delta = world - seat.worldCenter;
      final depth = delta.dx * forward.dx + delta.dy * forward.dy;
      final across = delta.dx * right.dx + delta.dy * right.dy;
      final rise = height - eyeHeight;
      final perspective =
          focal / math.max(18.0, depth * pitchCos - rise * pitchSin);
      return Offset(
        size.width / 2 + across * perspective,
        size.height * .44 - (depth * pitchSin + rise * pitchCos) * perspective,
      );
    }

    void polygon(Iterable<Offset> points, Color color, {bool stroke = false}) {
      final path = Path()..addPolygon(points.toList(), true);
      canvas.drawPath(
        path,
        _paint
          ..style = stroke ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = 1
          ..color = color,
      );
    }

    void fieldRect(Rect rect, Color color, {bool stroke = false}) {
      polygon(
        [
          project(rect.topLeft),
          project(rect.topRight),
          project(rect.bottomRight),
          project(rect.bottomLeft),
        ],
        color,
        stroke: stroke,
      );
    }

    Iterable<Offset> rim(
      double from,
      double to,
      double depth,
      double height,
    ) sync* {
      const steps = 40;
      for (var step = 0; step <= steps; step++) {
        final angle = from + (to - from) * step / steps;
        yield project(StadiumGeometry.ringPoint(angle, depth), height);
      }
    }

    final far = seat.section.angle + math.pi;
    final left = far - 1.72;
    final rightEdge = far + 1.72;

    canvas.drawRect(
      Offset.zero & size,
      _paint..color = const Color(0xFFE5EAE3),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * .55, size.width, size.height * .45),
      _paint..color = const Color(0xFFC6C9B6),
    );
    polygon([
      ...rim(left, rightEdge, 1.23, 57),
      ...rim(rightEdge, left, .95, 48),
    ], const Color(0xFF996E4E));
    polygon([
      ...rim(left, rightEdge, .98, 48),
      ...rim(rightEdge, left, 0, 2),
    ], const Color(0xFFCFC7B6));

    for (var tier = 4; tier >= 0; tier--) {
      final depth = .06 + tier * .18;
      final height = 5.0 + tier * 8;
      polygon([
        ...rim(left, rightEdge, depth + .14, height + 5),
        ...rim(rightEdge, left, depth, height),
      ], tier.isEven ? const Color(0xFF667969) : const Color(0xFF7F8E78));
    }
    _paint
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFFDDD4BF)
      ..strokeWidth = 2.7;
    for (var step = -2; step < 2; step++) {
      final angle = far + (step + .5) * math.pi / 4;
      canvas.drawLine(
        project(StadiumGeometry.ringPoint(angle, .92), 41),
        project(StadiumGeometry.ringPoint(angle, 0), 2),
        _paint,
      );
    }

    polygon([
      ...rim(left, rightEdge, 0, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ], const Color(0xFFC6C9B6));

    const pitch = StadiumGeometry.pitch;
    final stripeWidth = pitch.width / 10;
    for (var stripe = 0; stripe < 10; stripe++) {
      fieldRect(
        Rect.fromLTWH(
          pitch.left + stripe * stripeWidth,
          pitch.top,
          stripeWidth,
          pitch.height,
        ),
        stripe.isEven ? StadiumPalette.grass : StadiumPalette.grassStripe,
      );
    }
    final lines = pitch.deflate(11);
    fieldRect(lines, StadiumPalette.fieldLine, stroke: true);
    for (final side in [-1, 1]) {
      final edge = side == -1 ? lines.left : lines.right;
      fieldRect(
        Rect.fromPoints(
          Offset(edge, middle.dy - 49),
          Offset(edge - side * 44, middle.dy + 49),
        ),
        StadiumPalette.fieldLine,
        stroke: true,
      );
      final top = Offset(edge, middle.dy - 16);
      final bottom = Offset(edge, middle.dy + 16);
      final goal = Path()
        ..addPolygon([
          project(top),
          project(top, 8),
          project(bottom, 8),
          project(bottom),
        ], false);
      canvas.drawPath(goal, _paint);
    }
    canvas.drawLine(
      project(Offset(middle.dx, lines.top)),
      project(Offset(middle.dx, lines.bottom)),
      _paint,
    );
    polygon(
      [
        for (var step = 0; step < 32; step++)
          project(middle + Offset.fromDirection(step * math.pi / 16, 25)),
      ],
      StadiumPalette.fieldLine,
      stroke: true,
    );

    final rail = Path()
      ..moveTo(0, size.height * .93)
      ..lineTo(size.width, size.height * .96)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      rail,
      _paint
        ..style = PaintingStyle.fill
        ..color = StadiumPalette.dark,
    );
  }

  @override
  bool shouldRepaint(covariant _SeatViewPainter oldDelegate) =>
      oldDelegate.seat != seat;
}
