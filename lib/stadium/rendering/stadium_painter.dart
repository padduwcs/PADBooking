import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';
import 'stadium_halo.dart';
import 'stadium_palette.dart';

class StadiumPainter extends CustomPainter {
  StadiumPainter(
    this.camera,
    this.controller, {
    required this.geometry,
    required this.activeStand,
    required this.activeSection,
    required this.signal,
    required this.day,
  }) : super(
         repaint: Listenable.merge([
           camera,
           controller,
           activeStand,
           activeSection,
           signal,
         ]),
       ) {
    _structure = _record(_drawStructure);
    _rowText = [
      for (final row in StadiumSection.rowLabels.split(''))
        _text(
          row,
          9.4,
          day ? StadiumPalette.ink : StadiumPalette.onDark,
          shadow: true,
        ),
    ];
    for (final label
        in controller.stadium.seats.map((seat) => seat.label).toSet()) {
      _numbers[label] = _text(label, 7.2, StadiumPalette.arenaEdge);
    }
    for (final stand in StadiumStand.values) {
      _standLabels[stand] = _text(
        '${stand.code} ›',
        23,
        day ? StadiumPalette.ink : StadiumPalette.onDark,
      );
      _activeStandLabels[stand] = _text(
        '${stand.code} ›',
        23,
        day ? StadiumPalette.onDark : StadiumPalette.dark,
      );
      _standBadges[stand] = RRect.fromRectAndRadius(
        StadiumGeometry.standLabelBounds(stand),
        const Radius.circular(19),
      );
    }
  }

  final CameraController camera;
  final StadiumController controller;
  final StadiumSectionGeometry geometry;
  final ValueListenable<StadiumStand?> activeStand;
  final ValueListenable<StadiumSection?> activeSection;
  final Animation<double> signal;
  final bool day;
  final _fill = Paint();
  final _sample = Paint()..filterQuality = FilterQuality.medium;
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _numbers = <String, TextPainter>{};
  final _standLabels = <StadiumStand, TextPainter>{};
  final _activeStandLabels = <StadiumStand, TextPainter>{};
  final _standBadges = <StadiumStand, RRect>{};
  late final List<TextPainter> _rowText;
  late final _sectionLabels = {
    for (final section in controller.stadium.sections)
      section: (
        rows: [
          for (var row = 0; row < StadiumSection.rowLabels.length; row++)
            StadiumGeometry.rowLabelCenter(section, row),
        ],
        center: StadiumGeometry.sectionLabelCenter(section),
        code: _text(
          section.id,
          10.7,
          day
              ? _sectionInk(section.type)
              : Color.lerp(
                  _sectionInk(section.type),
                  StadiumPalette.onDark,
                  .42,
                )!,
          shadow: true,
        ),
      ),
  };
  late final ui.Picture _structure;
  late final _halo = StadiumHalo.record(day: day);
  late final Rect _textureBounds = controller.stadium.bounds.inflate(52);
  static const _textureSide = 1200;
  static const _textureSource = Rect.fromLTWH(
    0,
    0,
    _textureSide * 1.0,
    _textureSide * 1.0,
  );
  ui.Image? _overviewTexture;

  ui.Image _rasterizeOverview() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder, _textureSource)
      ..scale(
        _textureSide / _textureBounds.width,
        _textureSide / _textureBounds.height,
      )
      ..translate(-_textureBounds.left, -_textureBounds.top)
      ..drawPicture(_structure);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_textureSide, _textureSide);
    picture.dispose();
    return image;
  }

  ui.Picture _record(void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder, controller.stadium.bounds));
    return recorder.endRecording();
  }

  void _drawStructure(Canvas canvas) {
    _drawRoof(canvas);
    canvas.drawPath(
      StadiumGeometry.ring(0),
      _fill..color = day ? const Color(0xFFC6CAB2) : const Color(0xFF283530),
    );
    _drawPitch(canvas);

    for (final entry in geometry.shapes.entries) {
      final section = entry.key;
      final ink = _sectionInk(section.type);
      final zone = day
          ? StadiumPalette.zone(section.type)
          : StadiumPalette.deck(section.type);
      final center = StadiumGeometry.sectionCenter(section);
      canvas.drawPath(
        entry.value,
        _fill
          ..shader = ui.Gradient.radial(center, 315, [
            zone,
            Color.lerp(
              zone,
              day ? ink : StadiumPalette.arena,
              day ? .23 : .48,
            )!,
          ]),
      );
      _fill.shader = null;
      canvas.drawPath(
        entry.value,
        _stroke
          ..color = ink.withValues(alpha: .55)
          ..strokeWidth = 1.1,
      );
      _stroke
        ..color = ink.withValues(alpha: .32)
        ..strokeWidth = 1.3;
      const half = StadiumGeometry.halfStandAngle - .025;
      final angle = StadiumGeometry.angleOf(section.stand);
      for (var row = 0; row < 4; row++) {
        final depth =
            (StadiumGeometry.rowDepth(section.tier, row) +
                StadiumGeometry.rowDepth(section.tier, row + 1)) /
            2;
        canvas.drawPath(
          StadiumGeometry.arc(angle - half, half * 2, depth),
          _stroke,
        );
      }
    }
  }

  void _drawSurroundings(Canvas canvas) {
    final opacity = (1 - (camera.zoom - 1.08) / .25).clamp(0.0, 1.0);
    if (opacity == 0) return;
    final center = camera.toScreen(StadiumGeometry.middle);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(.96 * camera.scale);
    if (opacity < 1) {
      canvas.saveLayer(
        Rect.fromCircle(center: Offset.zero, radius: 484),
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }
    canvas.drawPicture(_halo);
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  void _drawRoof(Canvas canvas) {
    final perimeter = StadiumGeometry.ring(StadiumGeometry.roofEdge);
    canvas.drawPath(
      perimeter.shift(const Offset(0, 10)),
      _fill..color = day ? const Color(0x39665129) : const Color(0xFF382423),
    );
    canvas.drawPath(
      perimeter.shift(const Offset(0, 5)),
      _fill..color = day ? const Color(0xFFAB7B4A) : const Color(0xFF805636),
    );
    canvas.drawPath(
      perimeter,
      _fill
        ..shader = ui.Gradient.linear(
          const Offset(105, 48),
          const Offset(550, 684),
          day
              ? const [
                  Color(0xFFF7DDA1),
                  Color(0xFFE6AA63),
                  Color(0xFFBD8249),
                  Color(0xFFE8BC79),
                ]
              : const [
                  Color(0xFFFFD792),
                  Color(0xFFDC9D56),
                  Color(0xFF936039),
                  Color(0xFFD29D5E),
                ],
          const [0, .36, .71, 1],
        ),
    );
    _fill.shader = null;
    canvas.drawPath(
      perimeter,
      _stroke
        ..color = StadiumPalette.light
        ..strokeWidth = 1.65
        ..shader = day
            ? null
            : ui.Gradient.linear(
                const Offset(360, 0),
                const Offset(360, 720),
                const [Color(0xFFFFEABE), Color(0xFFC38E4C), Color(0xFFF7B95D)],
                const [0, .53, 1],
              ),
    );
    _stroke
      ..shader = null
      ..color = const Color(0xFFEDD2A3).withValues(alpha: .53)
      ..strokeWidth = 1.6;
    for (final depth in [1.055, 1.181]) {
      canvas.drawPath(StadiumGeometry.ring(depth), _stroke);
    }
    _stroke
      ..color = const Color(0xFF503527).withValues(alpha: .77)
      ..strokeWidth = 1.2;
    for (final stand in StadiumStand.values) {
      final start = StadiumGeometry.angleOf(stand) + .091;
      final pattern = Path()
        ..addPolygon([
          for (var rib = 0; rib <= 42; rib++)
            StadiumGeometry.ringPoint(
              start + rib * (math.pi / 2 - .182) / 42,
              rib.isEven ? 1.061 : 1.16,
            ),
        ], false);
      canvas.drawPath(pattern, _stroke);
      for (var lamp = 0; !day && lamp <= 12; lamp++) {
        final point = StadiumGeometry.ringPoint(
          start + lamp * (math.pi / 2 - .182) / 12,
          1.035,
        );
        canvas.drawCircle(point, 3.3, _fill..color = const Color(0xFF967552));
        canvas.drawCircle(point, 1.5, _fill..color = StadiumPalette.light);
      }
    }
    final concourse = StadiumGeometry.ring(StadiumGeometry.roofInner);
    canvas.drawPath(
      concourse,
      _fill..color = day ? const Color(0xFFE4DCC5) : const Color(0xFF354340),
    );
    canvas.drawPath(
      concourse,
      _stroke
        ..color = const Color(0xFF83684E)
        ..strokeWidth = 1.5,
    );
    canvas.drawPath(
      StadiumGeometry.ring(StadiumGeometry.tierGapEnd),
      _fill..color = day ? const Color(0xFFCBC5B0) : const Color(0xFF293432),
    );
    canvas.drawPath(
      StadiumGeometry.ring(StadiumGeometry.tierGapStart),
      _fill..color = day ? const Color(0xFFE4DCC5) : const Color(0xFF34433D),
    );
  }

  void _drawPitch(Canvas canvas) {
    const pitch = StadiumGeometry.pitch;
    final base = RRect.fromRectAndRadius(pitch, const Radius.circular(5));
    canvas.drawRRect(
      base.inflate(7),
      _fill..color = day ? const Color(0xFFA2AB89) : const Color(0xFF172520),
    );
    canvas.drawRRect(base.inflate(3), _fill..color = const Color(0xFF648368));
    canvas.save();
    canvas.clipRRect(base);
    final stripeWidth = pitch.width / 10;
    for (var stripe = 0; stripe < 10; stripe++) {
      _fill.color = stripe.isEven
          ? (day ? const Color(0xFF4F8E4D) : StadiumPalette.turf)
          : (day ? const Color(0xFF62A257) : StadiumPalette.turfStripe);
      canvas.drawRect(
        Rect.fromLTWH(
          pitch.left + stripe * stripeWidth,
          pitch.top,
          stripeWidth,
          pitch.height,
        ),
        _fill,
      );
    }
    canvas.drawRect(
      pitch,
      _fill
        ..shader = ui.Gradient.radial(
          StadiumGeometry.middle,
          165,
          day
              ? const [Color(0x22FFF8B6), Color(0x1211271C), Color(0x3B122722)]
              : const [Color(0x22FFF8B6), Color(0x2911271C), Color(0x74122722)],
          const [0, .72, 1],
        ),
    );
    _fill.shader = null;
    canvas.restore();

    final lines = pitch.deflate(11);
    const center = StadiumGeometry.middle;
    _stroke
      ..strokeWidth = 1.5
      ..color = StadiumPalette.fieldLine;
    canvas.drawRect(lines, _stroke);
    canvas.drawLine(
      Offset(center.dx, lines.top),
      Offset(center.dx, lines.bottom),
      _stroke,
    );
    canvas.drawCircle(center, 25, _stroke);
    _fill.color = _stroke.color;
    canvas.drawCircle(center, 2.1, _fill);
    for (final side in [-1, 1]) {
      final edge = side == -1 ? lines.left : lines.right;
      canvas.drawRect(
        Rect.fromPoints(
          Offset(edge, center.dy - 49),
          Offset(edge - side * 44, center.dy + 49),
        ),
        _stroke,
      );
      canvas.drawRect(
        Rect.fromPoints(
          Offset(edge, center.dy - 22),
          Offset(edge - side * 16, center.dy + 22),
        ),
        _stroke,
      );
      canvas.drawCircle(Offset(edge - side * 31, center.dy), 1.9, _fill);
      canvas.drawRect(
        Rect.fromPoints(
          Offset(edge, center.dy - 16),
          Offset(edge + side * StadiumGeometry.goalDepth, center.dy + 16),
        ),
        _stroke,
      );
    }
  }

  Color _sectionInk(SectionType type) =>
      day ? StadiumPalette.zoneInk(type) : StadiumPalette.deckLight(type);

  void _drawSectionLabels(
    Canvas canvas,
    Rect visible,
    Iterable<StadiumSection> sections,
  ) {
    for (final section in sections) {
      final labels = _sectionLabels[section]!;
      for (final (row, center) in labels.rows.indexed) {
        if (visible.contains(center)) {
          _uprightText(canvas, _rowText[row], center);
        }
      }
      if (visible.contains(labels.center)) {
        _uprightText(canvas, labels.code, labels.center);
      }
    }
  }

  TextPainter _text(
    String label,
    double size,
    Color color, {
    bool shadow = false,
  }) => TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(
        fontFamily: 'Be Vietnam Pro',
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w700,
        shadows: shadow && !day
            ? const [
                Shadow(
                  color: Color(0xD916130E),
                  offset: Offset(0, .55),
                  blurRadius: 1.5,
                ),
              ]
            : null,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void _centerText(Canvas canvas, TextPainter text, Offset center) {
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
  }

  void _keepUpright(Canvas canvas, Offset center) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-camera.angle);
    canvas.translate(-center.dx, -center.dy);
  }

  void _uprightText(Canvas canvas, TextPainter text, Offset center) {
    if (camera.angle == 0) {
      _centerText(canvas, text, center);
      return;
    }
    _keepUpright(canvas, center);
    _centerText(canvas, text, center);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (camera.viewport.isEmpty) return;
    final visible = camera.visibleWorld.inflate(Seat.radius + 3);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // The light stays upright and outside the square texture of the structure.
    _drawSurroundings(canvas);
    canvas.translate(camera.offset.dx, camera.offset.dy);
    canvas.scale(camera.scale);
    canvas.rotate(camera.angle);
    if (camera.scale < .76) {
      canvas.drawImageRect(
        _overviewTexture ??= _rasterizeOverview(),
        _textureSource,
        _textureBounds,
        _sample,
      );
    } else {
      canvas.drawPicture(_structure);
    }

    final stand = activeStand.value;
    final sections = controller.viewedSections(stand, activeSection.value);
    for (final section in sections) {
      final shape = geometry.shapes[section]!;
      final glow = _sectionInk(section.type);
      canvas.drawPath(shape, _fill..color = glow.withValues(alpha: .13));
      canvas.drawPath(
        shape,
        _stroke
          ..color = glow
          ..strokeWidth = 2,
      );
    }
    for (final entry in _standBadges.entries) {
      final isActive = entry.key == stand;
      final bounds = entry.value;
      if (camera.visibleUprightBounds(bounds.outerRect) == null) continue;
      if (camera.angle != 0) _keepUpright(canvas, bounds.center);
      canvas.drawRRect(
        bounds.shift(const Offset(0, 2)),
        _fill..color = StadiumPalette.dark,
      );
      canvas.drawRRect(
        bounds,
        _fill
          ..color = isActive
              ? (day ? StadiumPalette.accent : StadiumPalette.light)
              : (day ? StadiumPalette.paper : StadiumPalette.arenaEdge),
      );
      canvas.drawRRect(
        bounds,
        _stroke
          ..color = day ? StadiumPalette.accent : StadiumPalette.light
          ..strokeWidth = 1.8,
      );
      final labels = isActive ? _activeStandLabels : _standLabels;
      _centerText(canvas, labels[entry.key]!, bounds.center);
      if (camera.angle != 0) canvas.restore();
    }
    final showNumbers = camera.scale >= 1.02;
    if (camera.scale >= .82) {
      _drawSectionLabels(canvas, visible, sections);
    }

    for (final seat in controller.stadium.seats) {
      final center = seat.worldCenter;
      if (!visible.contains(center)) continue;
      final status = controller.statusOf(seat);
      final focused = controller.focused == seat;
      final visibleThroughFilter = controller.isSeatVisible(
        seat,
        status: status,
      );
      final alpha = visibleThroughFilter ? 1.0 : .18;

      _fill.color = StadiumPalette.status(status).withValues(alpha: alpha);
      canvas.drawCircle(center, Seat.radius, _fill);
      if (status == SeatStatus.available) {
        _stroke
          ..color = StadiumPalette.arenaEdge.withValues(alpha: .68 * alpha)
          ..strokeWidth = .8;
        canvas.drawCircle(center, Seat.radius, _stroke);
      }
      if (!visibleThroughFilter) continue;

      if (focused || status == SeatStatus.selected) {
        _stroke
          ..color = focused
              ? (day ? StadiumPalette.ink : StadiumPalette.onDark)
              : (day ? StadiumPalette.accent : StadiumPalette.selection)
          ..strokeWidth = focused ? 1.65 : 1.0;
        canvas.drawCircle(center, Seat.radius + 2, _stroke);
      }
      if (focused && signal.isAnimating) {
        final pulse = Curves.easeOut.transform(signal.value);
        _stroke
          ..color = (day ? StadiumPalette.accent : StadiumPalette.light)
              .withValues(alpha: (1 - pulse) * .92)
          ..strokeWidth = 1.9 / camera.scale;
        canvas.drawCircle(
          center,
          Seat.radius + 2 + (4 + 18 * pulse) / camera.scale,
          _stroke,
        );
      }
      if (status == SeatStatus.locked) {
        _stroke
          ..color = StadiumPalette.onDark
          ..strokeWidth = 1.25;
        const diagonal = Offset(2.45, 2.45);
        const opposite = Offset(2.45, -2.45);
        canvas.drawLine(center - diagonal, center + diagonal, _stroke);
        canvas.drawLine(center - opposite, center + opposite, _stroke);
      } else if (showNumbers) {
        _uprightText(canvas, _numbers[seat.label]!, center);
      } else if (status == SeatStatus.selected) {
        canvas.drawCircle(center, 2.1, _fill..color = StadiumPalette.arenaEdge);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StadiumPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.camera != camera ||
      oldDelegate.geometry != geometry ||
      oldDelegate.activeStand != activeStand ||
      oldDelegate.activeSection != activeSection ||
      oldDelegate.signal != signal ||
      oldDelegate.day != day;

  void dispose() {
    _overviewTexture?.dispose();
    _halo.dispose();
    _structure.dispose();
    for (final text in [
      ..._numbers.values,
      ..._standLabels.values,
      ..._activeStandLabels.values,
      ..._rowText,
      for (final labels in _sectionLabels.values) labels.code,
    ]) {
      text.dispose();
    }
  }
}
