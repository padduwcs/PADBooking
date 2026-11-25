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
    final tier = seat.section.tier;
    final eyeHeight =
        StadiumGeometry.deckElevation(
          tier,
          StadiumGeometry.rowDepth(tier, row),
        ) +
        10;
    final pitchAngle = math.atan2(eyeHeight, direction.distance) * .72;
    final pitchSin = math.sin(pitchAngle);
    final pitchCos = math.cos(pitchAngle);
    final focal = size.width * .57;
    final directionAngle = math.atan2(forward.dy, forward.dx);
    final left = directionAngle - 1.65;
    final rightEdge = directionAngle + 1.65;

    Offset project(Offset world, [double height = 0]) {
      final delta = world - seat.worldCenter;
      final depth = delta.dx * forward.dx + delta.dy * forward.dy;
      final across = delta.dx * right.dx + delta.dy * right.dy;
      final rise = height - eyeHeight;
      final perspective =
          focal / math.max(18.0, depth * pitchCos - rise * pitchSin);
      return Offset(
        size.width / 2 + across * perspective,
        size.height * .47 - (depth * pitchSin + rise * pitchCos) * perspective,
      );
    }

    Iterable<Offset> rim(
      double from,
      double to,
      double depth,
      double height,
    ) sync* {
      const steps = 48;
      for (var step = 0; step <= steps; step++) {
        final angle = from + (to - from) * step / steps;
        yield project(StadiumGeometry.ringPoint(angle, depth), height);
      }
    }

    void polygon(Iterable<Offset> points, Color color, {bool stroke = false}) {
      canvas.drawPath(
        Path()..addPolygon(points.toList(), true),
        _paint
          ..style = stroke ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = 1
          ..color = color,
      );
    }

    void band(
      double near,
      double nearHeight,
      double far,
      double farHeight,
      Color color,
    ) {
      polygon([
        ...rim(left, rightEdge, far, farHeight),
        ...rim(rightEdge, left, near, nearHeight),
      ], color);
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

    canvas.drawRect(
      Offset.zero & size,
      _paint..color = const Color(0xFFE5EAE3),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * .53, size.width, size.height * .47),
      _paint..color = StadiumPalette.concourse,
    );

    band(1, 65, 1.12, 87, const Color(0xFFAF916B));
    band(
      StadiumGeometry.roofInner,
      81,
      StadiumGeometry.roofEdge,
      91,
      StadiumPalette.roof,
    );
    band(
      StadiumGeometry.roofInner,
      81,
      StadiumGeometry.roofInner,
      84,
      StadiumPalette.roofHighlight,
    );

    for (final tier in StadiumTier.values.reversed) {
      final (inner, outer) = StadiumGeometry.tierBounds(tier);
      final base = tier == StadiumTier.upper
          ? const Color(0xFF4F625A)
          : const Color(0xFF617761);
      final tint = Color.lerp(base, StadiumPalette.paper, .19)!;
      for (var row = 4; row >= 0; row--) {
        final near = inner + (outer - inner) * row / 5;
        final far = inner + (outer - inner) * (row + 1) / 5;
        band(
          near,
          StadiumGeometry.deckElevation(tier, near),
          far,
          StadiumGeometry.deckElevation(tier, far),
          row.isEven ? base : tint,
        );
      }
      final deck = StadiumGeometry.deckElevation(tier, inner);
      band(
        inner,
        tier == StadiumTier.upper ? deck - 6 : 0,
        inner,
        deck,
        StadiumPalette.roofEdge,
      );

      _paint
        ..style = PaintingStyle.stroke
        ..color = StadiumPalette.concourse
        ..strokeWidth = tier == StadiumTier.lower ? 2.3 : 1.7;
      for (var aisle = -3; aisle <= 3; aisle++) {
        final angle = (aisle + .5) * math.pi / 2;
        if (angle < left || angle > rightEdge) continue;
        canvas.drawLine(
          project(
            StadiumGeometry.ringPoint(angle, inner),
            StadiumGeometry.deckElevation(tier, inner),
          ),
          project(
            StadiumGeometry.ringPoint(angle, outer),
            StadiumGeometry.deckElevation(tier, outer),
          ),
          _paint,
        );
      }
    }

    polygon([
      ...rim(left, rightEdge, 0, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ], StadiumPalette.concourse);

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

    polygon([
      Offset(0, size.height * .94),
      Offset(size.width, size.height * .963),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ], StadiumPalette.dark);
  }

  @override
  bool shouldRepaint(covariant _SeatViewPainter oldDelegate) =>
      oldDelegate.seat != seat;
}
