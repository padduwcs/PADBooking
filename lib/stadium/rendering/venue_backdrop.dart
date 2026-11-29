import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'stadium_palette.dart';

/// Viewport artwork stays outside the interactive stadium layers.
class VenueBackdrop extends StatelessWidget {
  const VenueBackdrop({super.key, required this.intro});

  final bool intro;

  @override
  Widget build(BuildContext context) {
    final day = Theme.of(context).brightness == Brightness.light;
    final metal = day ? const Color(0xFF935A29) : const Color(0xFFCC9D50);
    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, space) {
            final width = space.maxWidth;
            final height = space.maxHeight;
            final portrait = width < height * .85;
            Widget artwork(String file, double opacity) => Image.asset(
              'assets/stadium/$file.webp',
              fit: BoxFit.fill,
              color: metal.withValues(alpha: opacity),
              colorBlendMode: BlendMode.srcIn,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _VenueLighting(day: day, intro: intro),
                ),
                if (portrait && intro) ...[
                  Positioned(
                    top: -height * .127,
                    left: -width * .42,
                    right: -width * .42,
                    height: height * 1.26,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xBFFFFFFF),
                          Color(0x59FFFFFF),
                          Color(0x00FFFFFF),
                          Color(0x00FFFFFF),
                          Color(0x59FFFFFF),
                          Color(0xBFFFFFFF),
                        ],
                        stops: [0, .19, .33, .69, .84, 1],
                      ).createShader,
                      child: artwork('ngoc-lu-relief', day ? .15 : .12),
                    ),
                  ),
                  Positioned(
                    top: height * .327,
                    left: 0,
                    right: 0,
                    height: height * .533,
                    child: artwork('intro-birds', day ? .45 : .54),
                  ),
                ],
                if (portrait && !intro) ...[
                  Positioned(
                    top: height * .148,
                    left: 0,
                    right: 0,
                    height: width * .261,
                    child: artwork('booking-architecture', day ? .34 : .49),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: width * .177,
                    child: artwork('booking-ribbons', day ? .38 : .58),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _VenueLighting extends CustomPainter {
  const _VenueLighting({required this.day, required this.intro});

  final bool day;
  final bool intro;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h * (intro ? .54 : .46));
    final ink = Paint();
    canvas.drawRect(
      Offset.zero & size,
      ink
        ..shader = ui.Gradient.radial(
          center,
          size.longestSide * .68,
          day
              ? const [Color(0xFFF8E8C9), Color(0xFFF8EFDF), Color(0xFFE8D9C1)]
              : intro
              ? const [Color(0xFF182E21), Color(0xFF0A231A), Color(0xFF041711)]
              : const [Color(0xFF17382B), Color(0xFF082219), Color(0xFF031912)],
          const [0, .48, 1],
        ),
    );
    if (!intro) return;

    final gold = day ? StadiumPalette.bronze : const Color(0xFFFAC66F);
    if (w >= h * .85) return;

    final frame = Rect.fromCenter(
      center: Offset(w / 2, h * .531),
      width: w * 1.28,
      height: h * .704,
    );
    final wash = Rect.fromCenter(
      center: center,
      width: w * 1.18,
      height: h * .55,
    );
    canvas.save();
    canvas.translate(wash.center.dx, wash.center.dy);
    canvas.scale(wash.width / 2, wash.height / 2);
    canvas.drawCircle(
      Offset.zero,
      1,
      ink
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [
            gold.withValues(alpha: .18),
            gold.withValues(alpha: day ? .10 : .105),
            gold.withValues(alpha: 0),
          ],
          const [0, .60, 1],
        ),
    );
    canvas.restore();

    canvas.save();
    canvas.translate(w / 2, h * .626);
    canvas.scale(w * .54, h * .116);
    final shade = day ? const Color(0xFF765532) : const Color(0xFF020D09);
    canvas.drawCircle(
      Offset.zero,
      1,
      ink
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [
            shade.withValues(alpha: day ? .23 : .62),
            shade.withValues(alpha: day ? .12 : .40),
            shade.withValues(alpha: 0),
          ],
          const [0, .6, 1],
        ),
    );
    canvas.restore();

    ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = ui.Gradient.linear(
        frame.topCenter,
        frame.bottomCenter,
        [
          gold.withValues(alpha: day ? .56 : .78),
          gold.withValues(alpha: .15),
          gold.withValues(alpha: .15),
          gold.withValues(alpha: day ? .45 : .71),
        ],
        const [0, .28, .72, 1],
      );
    canvas.drawOval(frame, ink);

    if (!day) {
      final glint = const Color(0xFFFFDE91);
      for (final point in [frame.topCenter, frame.bottomCenter]) {
        ink
          ..strokeWidth = 2
          ..shader = ui.Gradient.radial(point, w * .24, [
            glint.withValues(alpha: .92),
            glint.withValues(alpha: 0),
          ])
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawOval(frame, ink);
        ink
          ..strokeWidth = 1.35
          ..maskFilter = null;
        canvas.drawOval(frame, ink);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _VenueLighting oldDelegate) =>
      oldDelegate.day != day || oldDelegate.intro != intro;
}
