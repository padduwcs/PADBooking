import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_geometry.dart';
import '../rendering/stadium_palette.dart';

Future<void> showSeatView(BuildContext context, Seat seat) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    title: const Text('Góc nhìn mô phỏng'),
    content: SizedBox(
      width: 400,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 1.85,
                child: CustomPaint(painter: _SeatViewPainter(seat)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${seat.section.type.label} · ${seat.id}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const Text(
              'Minh họa hướng nhìn ra sân theo phân khu và hàng.',
              style: TextStyle(color: StadiumPalette.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Đóng'),
      ),
    ],
  ),
);

class _SeatViewPainter extends CustomPainter {
  _SeatViewPainter(this.seat);

  final Seat seat;
  final _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final center = StadiumGeometry.middle;
    final direction = center - seat.worldCenter;
    final forward = direction / direction.distance;
    final right = Offset(forward.dy, -forward.dx);
    final eyePosition = seat.worldCenter - forward * 24;
    final eyeHeight =
        switch (seat.section.type) {
          SectionType.vip => 68.0,
          SectionType.standard => 94.0,
          SectionType.standing => 42.0,
        } +
        (seat.row.codeUnitAt(0) - 'A'.codeUnitAt(0)) * 4;
    final pitchAngle = math.atan2(eyeHeight, direction.distance) * .58;
    final pitchSin = math.sin(pitchAngle);
    final pitchCos = math.cos(pitchAngle);
    final focalLength = size.width * .69;

    Offset project(Offset world, [double height = 0]) {
      final delta = world - eyePosition;
      final depth = delta.dx * forward.dx + delta.dy * forward.dy;
      final across = delta.dx * right.dx + delta.dy * right.dy;
      final rise = height - eyeHeight;
      final perspective =
          focalLength / math.max(12, depth * pitchCos - rise * pitchSin);
      return Offset(
        size.width / 2 + across * perspective,
        size.height * .4 - (depth * pitchSin + rise * pitchCos) * perspective,
      );
    }

    void polygon(List<Offset> points, Color color) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, _paint..color = color);
    }

    void fieldRect(Rect world, Color color, {bool outline = false}) {
      final path = Path()
        ..addPolygon([
          project(world.topLeft),
          project(world.topRight),
          project(world.bottomRight),
          project(world.bottomLeft),
        ], true);
      canvas.drawPath(
        path,
        _paint
          ..style = outline ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = 1.15
          ..color = color,
      );
      _paint.style = PaintingStyle.fill;
    }

    final view = Offset.zero & size;
    canvas.drawRect(
      view,
      _paint
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7BAFEA), Color(0xFFCFE9F7), Color(0xFFF4F9DD)],
        ).createShader(view),
    );
    _paint.shader = null;
    const pitch = StadiumGeometry.pitch;
    final depth = pitch.longestSide * .58 + 44;
    final deckCenter = center + forward * depth;

    for (var band = 0; band < 5; band++) {
      final far = deckCenter + forward * (5 - band).toDouble() * 9;
      final near = far - forward * 9;
      final height = (5 - band) * 9.0;
      final left = -285.0;
      final rightEdge = 285.0;
      final bandColor = band.isEven
          ? const Color(0xFF416A90)
          : const Color(0xFF7296B6);
      polygon([
        project(far + right * left, height + 9),
        project(far + right * rightEdge, height + 9),
        project(near + right * rightEdge, height),
        project(near + right * left, height),
      ], bandColor);
    }
    final concourse = [
      project(deckCenter + right * -650),
      project(deckCenter + right * 650),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ];
    polygon(concourse, const Color(0xFFADC3D3));
    final deckLeft = deckCenter - right * 285;
    final deckRight = deckCenter + right * 285;
    polygon([
      project(deckLeft, 9),
      project(deckRight, 9),
      project(deckRight),
      project(deckLeft),
    ], const Color(0xFF4C6F8C));

    for (var stripe = 0; stripe < 10; stripe++) {
      fieldRect(
        Rect.fromLTRB(
          pitch.left + stripe * 30,
          pitch.top,
          pitch.left + (stripe + 1) * 30,
          pitch.bottom,
        ),
        stripe.isEven ? const Color(0xFF2E9569) : const Color(0xFF48A975),
      );
    }
    const lines = Color(0xFFE1F6E1);
    final touchline = pitch.deflate(12);
    fieldRect(touchline, lines, outline: true);
    fieldRect(
      Rect.fromLTRB(touchline.left, 282, touchline.left + 43, 378),
      lines,
      outline: true,
    );
    fieldRect(
      Rect.fromLTRB(touchline.right - 43, 282, touchline.right, 378),
      lines,
      outline: true,
    );
    _paint
      ..color = lines
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      project(Offset(360, touchline.top)),
      project(Offset(360, touchline.bottom)),
      _paint,
    );
    final centerCircle = Path()
      ..addPolygon([
        for (var i = 0; i < 40; i++)
          project(
            center +
                Offset(math.cos(i * math.pi / 20), math.sin(i * math.pi / 20)) *
                    29,
          ),
      ], true);
    canvas.drawPath(centerCircle, _paint);
    for (final x in [touchline.left, touchline.right]) {
      final top = Offset(x, 314);
      final bottom = Offset(x, 346);
      canvas.drawPath(
        Path()..addPolygon([
          project(top),
          project(top, 10),
          project(bottom, 10),
          project(bottom),
        ], false),
        _paint..strokeWidth = 2,
      );
    }

    _paint.style = PaintingStyle.fill;
    polygon([
      Offset(0, size.height * .88),
      Offset(size.width, size.height * .95),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ], const Color(0xFF1B3856));
    canvas.drawLine(
      Offset(0, size.height * .88),
      Offset(size.width, size.height * .95),
      _paint
        ..color = const Color(0xFF7594B6)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _SeatViewPainter oldDelegate) =>
      oldDelegate.seat != seat;
}
