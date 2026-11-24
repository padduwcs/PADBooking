import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:material_ui/material_ui.dart';

import '../rendering/stadium_palette.dart';

class AuroraHeader extends StatelessWidget {
  const AuroraHeader({
    super.key,
    required this.compact,
    required this.sections,
    required this.positions,
  });

  final bool compact;
  final int sections;
  final int positions;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 17 : 23),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 230),
        curve: Curves.easeInOutCubic,
        height: compact ? 58 : 124,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RepaintBoundary(child: CustomPaint(painter: _AuroraCover())),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: compact ? 146 : 205,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!compact)
                          const Text(
                            'SÂN VẬN ĐỘNG',
                            style: TextStyle(
                              color: Color(0xFFACD5FA),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.3,
                            ),
                          ),
                        Text(
                          'Aurora',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: compact ? 25 : 39,
                            letterSpacing: -1.5,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$sections khán đài · $positions vị trí',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFD0E2FB),
                            fontSize: compact ? 10 : 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AuroraCover extends CustomPainter {
  const _AuroraCover();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final paint = Paint();
    canvas.drawRect(
      bounds,
      paint
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF0B193E), Color(0xFF142E68), Color(0xFF344AC0)],
          stops: [0, .52, 1],
        ).createShader(bounds),
    );

    canvas.save();
    canvas.translate(size.width * .77, size.height * .61);
    canvas.scale(size.height / 124);
    canvas.rotate(-.29);

    const glowBounds = Rect.fromLTRB(-180, -103, 215, 95);
    canvas.drawOval(
      glowBounds,
      paint
        ..shader = const RadialGradient(
          colors: [Color(0xB6786DFF), Color(0x8B416CF3), Color(0x00416CF3)],
          stops: [0, .46, 1],
        ).createShader(glowBounds),
    );
    paint.shader = null;
    for (var i = 0; i < 7; i++) {
      final spread = i * 6.0;
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7
        ..color = const Color(0xFF87C4FF).withValues(alpha: .31 - i * .035);
      canvas.drawArc(
        Rect.fromCenter(
          center: const Offset(4, -5),
          width: 223 + spread * 3,
          height: 81 + spread * 1.5,
        ),
        math.pi * 1.01,
        math.pi * 1.68,
        false,
        paint,
      );
    }

    const bowl = Rect.fromLTWH(-101, -36, 202, 74);
    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF122A64);
    canvas.drawOval(bowl.shift(const Offset(0, 12)), paint);
    paint.shader = const LinearGradient(
      colors: [Color(0xFF5C82F9), Color(0xFF5264DC), Color(0xFF9B85FF)],
    ).createShader(bowl);
    canvas.drawOval(bowl, paint);
    paint.shader = null;
    for (var i = 0; i < 5; i++) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85
        ..color = i.isEven ? const Color(0xAA9CE2FF) : const Color(0x886B83EA);
      canvas.drawOval(bowl.deflate(3.5 + i * 3.3), paint);
    }

    final field = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-62, -20, 124, 42),
      const Radius.circular(14),
    );
    paint
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        colors: [Color(0xFF2578AE), Color(0xFF61D6CF)],
      ).createShader(field.outerRect);
    canvas.drawRRect(field, paint);
    paint
      ..shader = null
      ..style = PaintingStyle.stroke
      ..color = const Color(0xBBE2F6FF)
      ..strokeWidth = .8;
    canvas.drawRect(const Rect.fromLTRB(-45, -15, 45, 17), paint);
    canvas.drawLine(const Offset(0, -15), const Offset(0, 17), paint);
    canvas.drawOval(const Rect.fromLTWH(-10, -5, 20, 12), paint);
    canvas.drawRect(const Rect.fromLTWH(-45, -8, 11, 18), paint);
    canvas.drawRect(const Rect.fromLTWH(34, -8, 11, 18), paint);

    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFC8F4FF);
    for (final lamp in const [
      Offset(-79, -24),
      Offset(-45, -35),
      Offset(41, -34),
      Offset(84, -20),
    ]) {
      canvas.drawCircle(lamp, 2.2, paint);
    }
    canvas.restore();

    // The cover art shares its space with the venue name on small screens.
    canvas.drawRect(
      bounds,
      paint
        ..shader = const LinearGradient(
          colors: [Color(0xD40B193E), Color(0x800B193E), Color(0x000B193E)],
          stops: [0, .36, .72],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraCover oldDelegate) => false;
}

class StadiumMapBackdrop extends StatelessWidget {
  const StadiumMapBackdrop({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(painter: _MapPattern(), size: Size.infinite),
  );
}

class _MapPattern extends CustomPainter {
  const _MapPattern();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final paint = Paint()
      ..shader = const RadialGradient(
        radius: .84,
        colors: [Color(0xFFF1F6FF), StadiumPalette.map, Color(0xFFDCE7F9)],
      ).createShader(bounds);
    canvas.drawRect(bounds, paint);
    paint
      ..shader = null
      ..color = const Color(0xFFAABFDF).withValues(alpha: .58)
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round;
    final dots = <Offset>[
      for (var y = 11.0; y < size.height; y += 15)
        for (var x = 11.0; x < size.width; x += 15) Offset(x, y),
    ];
    canvas.drawPoints(PointMode.points, dots, paint);
  }

  @override
  bool shouldRepaint(covariant _MapPattern oldDelegate) => false;
}
