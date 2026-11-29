import 'dart:math' as math;
import 'dart:ui';

import 'stadium_palette.dart';

/// Reflected light surrounding the booking map's bronze roof.
abstract final class StadiumHalo {
  static const _radius = 418.0;

  static Picture record({required bool day}) {
    final recorder = PictureRecorder();
    _paint(
      Canvas(recorder, Rect.fromCircle(center: Offset.zero, radius: 484)),
      day,
    );
    return recorder.endRecording();
  }

  static void _paint(Canvas canvas, bool day) {
    final metal = day ? StadiumPalette.bronze : StadiumPalette.gold;
    final glow = day ? const Color(0xFFC99150) : const Color(0xFFFFCF74);
    const crown = Offset(0, -_radius);
    canvas.drawCircle(
      Offset.zero,
      475,
      Paint()
        ..shader = Gradient.radial(
          Offset.zero,
          475,
          [
            glow.withValues(alpha: 0),
            glow.withValues(alpha: 0),
            glow.withValues(alpha: day ? .07 : .105),
            glow.withValues(alpha: 0),
          ],
          const [0, .71, .84, 1],
        ),
    );
    if (!day) {
      canvas.save();
      canvas.translate(crown.dx, crown.dy);
      canvas.scale(155, 64);
      canvas.drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = Gradient.radial(
            Offset.zero,
            1,
            [
              glow.withValues(alpha: .34),
              glow.withValues(alpha: .11),
              glow.withValues(alpha: 0),
            ],
            const [0, .46, 1],
          ),
      );
      canvas.restore();
    }
    final light = Gradient.sweep(
      Offset.zero,
      [
        metal.withValues(alpha: .09),
        metal.withValues(alpha: .20),
        glow.withValues(alpha: day ? .40 : .43),
        metal.withValues(alpha: .09),
        metal.withValues(alpha: .19),
        glow.withValues(alpha: day ? .67 : .90),
        metal.withValues(alpha: .22),
        metal.withValues(alpha: .09),
      ],
      const [0, .14, .25, .43, .66, .75, .84, 1],
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = light;
    canvas.drawCircle(Offset.zero, _radius, stroke);
    if (!day) {
      final arc = Rect.fromCircle(center: Offset.zero, radius: _radius);
      const start = -math.pi / 2 - .63;
      const sweep = 1.26;
      stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7)
        ..shader = Gradient.radial(crown, 220, [
          glow.withValues(alpha: .77),
          glow.withValues(alpha: 0),
        ]);
      canvas.drawArc(arc, start, sweep, false, stroke);
      stroke
        ..strokeWidth = 2.6
        ..maskFilter = null
        ..shader = Gradient.radial(
          crown,
          195,
          const [Color(0xFFFFF3BE), Color(0xFFFCC96D), Color(0x00FCC96D)],
          const [0, .38, 1],
        );
      canvas.drawArc(arc, start, sweep, false, stroke);
    }
    stroke
      ..shader = null
      ..strokeWidth = .8
      ..color = metal.withValues(alpha: day ? .15 : .19);
    canvas.drawCircle(Offset.zero, 437, stroke);
  }
}
