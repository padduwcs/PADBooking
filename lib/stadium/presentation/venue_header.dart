import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../rendering/stadium_palette.dart';

class VenueHeader extends StatelessWidget {
  const VenueHeader({super.key, required this.compact, required this.inline});

  final bool compact;
  final bool inline;

  @override
  Widget build(BuildContext context) => Padding(
    padding: inline
        ? const EdgeInsets.fromLTRB(16, 4, 16, 4)
        : compact
        ? const EdgeInsets.fromLTRB(16, 5, 16, 7)
        : const EdgeInsets.fromLTRB(16, 12, 16, 13),
    child: Row(
      children: [
        Expanded(
          child: inline
              ? const Row(
                  children: [
                    Text(
                      'Trống Đồng',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.8,
                        color: StadiumPalette.ink,
                      ),
                    ),
                    SizedBox(width: 14),
                    Flexible(child: _VenueSubtitle()),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!compact)
                      const Text(
                        'SÂN VẬN ĐỘNG',
                        style: TextStyle(
                          color: StadiumPalette.accent,
                          fontSize: 10,
                          letterSpacing: 1.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      'Trống Đồng',
                      style: TextStyle(
                        fontSize: compact ? 24 : 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: compact ? -.8 : -1.65,
                        color: StadiumPalette.ink,
                        height: 1.13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const _VenueSubtitle(),
                  ],
                ),
        ),
        ExcludeSemantics(
          child: CustomPaint(
            size: Size.square(
              inline
                  ? 33
                  : compact
                  ? 37
                  : 61,
            ),
            painter: const _DrumMark(),
          ),
        ),
      ],
    ),
  );
}

class _VenueSubtitle extends StatelessWidget {
  const _VenueSubtitle();

  @override
  Widget build(BuildContext context) => const Text(
    'Hà Nội · Sơ đồ mô phỏng',
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(color: StadiumPalette.muted, fontSize: 11),
  );
}

class _DrumMark extends CustomPainter {
  const _DrumMark();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final stroke = Paint()
      ..color = StadiumPalette.bronze
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final fraction in [.94, .81, .59]) {
      canvas.drawCircle(center, radius * fraction, stroke);
    }

    final star = Path();
    for (var point = 0; point < 16; point++) {
      final angle = point * math.pi / 8 - math.pi / 2;
      final ray = radius * (point.isEven ? .49 : .18);
      final end = center + Offset(math.cos(angle), math.sin(angle)) * ray;
      if (point == 0) {
        star.moveTo(end.dx, end.dy);
      } else {
        star.lineTo(end.dx, end.dy);
      }
    }
    canvas.drawPath(star..close(), Paint()..color = StadiumPalette.accent);

    for (var tick = 0; tick < 24; tick++) {
      final angle = tick * math.pi / 12;
      final direction = Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawLine(
        center + direction * .66,
        center + direction * .74,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DrumMark oldDelegate) => false;
}
