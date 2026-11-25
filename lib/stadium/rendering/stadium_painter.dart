import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';
import 'stadium_palette.dart';

class StadiumPainter extends CustomPainter {
  StadiumPainter(
    this.camera,
    this.controller, {
    required this.geometry,
    required this.activeStand,
  }) : super(repaint: Listenable.merge([camera, controller, activeStand])) {
    _structure = _record(_drawStructure);
    _rows = _record(_drawRows);
    for (var number = 1; number <= 5; number++) {
      final label = '0$number';
      _lightNumbers[label] = _text(label, 7.2, StadiumPalette.onDark);
      _darkNumbers[label] = _text(label, 7.2, StadiumPalette.ink);
    }
    for (final stand in StadiumStand.values) {
      _activeLabels[stand] = _text(stand.code, 19, StadiumPalette.onDark);
      _standBadges[stand] = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: StadiumGeometry.standLabelCenter(stand),
          width: 32,
          height: 26,
        ),
        const Radius.circular(5),
      );
    }
  }

  final CameraController camera;
  final StadiumController controller;
  final StadiumSectionGeometry geometry;
  final ValueListenable<StadiumStand?> activeStand;
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _lightNumbers = <String, TextPainter>{};
  final _darkNumbers = <String, TextPainter>{};
  final _activeLabels = <StadiumStand, TextPainter>{};
  final _standBadges = <StadiumStand, RRect>{};
  late final ui.Picture _structure;
  late final ui.Picture _rows;

  ui.Picture _record(void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder, controller.stadium.bounds));
    return recorder.endRecording();
  }

  void _drawStructure(Canvas canvas) {
    _drawRoof(canvas);
    canvas.drawPath(
      StadiumGeometry.ring(0),
      _fill..color = StadiumPalette.concourse,
    );
    _drawPitch(canvas);

    for (final entry in geometry.shapes.entries) {
      final section = entry.key;
      final ink = StadiumPalette.zoneInk(section.type);
      final zone = StadiumPalette.zone(section.type);
      canvas.drawPath(
        entry.value,
        _fill
          ..color = section.tier == StadiumTier.upper
              ? Color.lerp(zone, ink, .08)!
              : zone,
      );
      canvas.drawPath(
        entry.value,
        _stroke
          ..color = ink.withValues(alpha: .62)
          ..strokeWidth = 1.3,
      );
      _stroke
        ..color = ink.withValues(alpha: .30)
        ..strokeWidth = .85;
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

    for (final stand in StadiumStand.values) {
      final label = _text(stand.code, 19, StadiumPalette.ink);
      _centerText(canvas, label, StadiumGeometry.standLabelCenter(stand));
      label.dispose();
    }
  }

  void _drawRoof(Canvas canvas) {
    final perimeter = StadiumGeometry.ring(StadiumGeometry.roofEdge);
    canvas.drawPath(
      perimeter.shift(const Offset(0, 5)),
      _fill..color = StadiumPalette.bronze,
    );
    canvas.drawPath(perimeter, _fill..color = StadiumPalette.roof);
    canvas.drawPath(
      perimeter,
      _stroke
        ..color = StadiumPalette.roofEdge
        ..strokeWidth = 1.8,
    );
    _stroke
      ..color = StadiumPalette.roofHighlight
      ..strokeWidth = 1.7;
    for (final depth in [1.05, 1.171, 1.186]) {
      canvas.drawPath(StadiumGeometry.ring(depth), _stroke);
    }
    _stroke
      ..color = StadiumPalette.roofEdge
      ..strokeWidth = 1.1;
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
    }
    final concourse = StadiumGeometry.ring(StadiumGeometry.roofInner);
    canvas.drawPath(concourse, _fill..color = StadiumPalette.paper);
    canvas.drawPath(
      concourse,
      _stroke
        ..color = StadiumPalette.roofEdge
        ..strokeWidth = 1.5,
    );
    canvas.drawPath(
      StadiumGeometry.ring(StadiumGeometry.tierGapEnd),
      _fill..color = StadiumPalette.concourse,
    );
    canvas.drawPath(
      StadiumGeometry.ring(StadiumGeometry.tierGapStart),
      _fill..color = StadiumPalette.paper,
    );
  }

  void _drawPitch(Canvas canvas) {
    const pitch = StadiumGeometry.pitch;
    final base = RRect.fromRectAndRadius(pitch, const Radius.circular(5));
    canvas.drawRRect(base.inflate(5), _fill..color = StadiumPalette.pitchApron);
    canvas.save();
    canvas.clipRRect(base);
    final stripeWidth = pitch.width / 10;
    for (var stripe = 0; stripe < 10; stripe++) {
      _fill.color = stripe.isEven
          ? StadiumPalette.grass
          : StadiumPalette.grassStripe;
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

  void _drawRows(Canvas canvas) {
    for (var row = 0; row < 5; row++) {
      final text = _text('ABCDE'[row], 8, StadiumPalette.ink);
      for (final section in controller.stadium.sections) {
        _centerText(canvas, text, StadiumGeometry.rowLabelCenter(section, row));
      }
      text.dispose();
    }
    for (final section in controller.stadium.sections) {
      final label = _text(section.id, 11, StadiumPalette.zoneInk(section.type));
      _centerText(canvas, label, StadiumGeometry.sectionLabelCenter(section));
      label.dispose();
    }
  }

  TextPainter _text(String label, double size, Color color) => TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(
        fontFamily: 'Be Vietnam Pro',
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  void _centerText(Canvas canvas, TextPainter text, Offset center) {
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (camera.viewport.isEmpty) return;
    final visible = Rect.fromPoints(
      camera.toWorld(Offset.zero),
      camera.toWorld(size.bottomRight(Offset.zero)),
    ).inflate(Seat.radius + 3);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(camera.offset.dx, camera.offset.dy);
    canvas.scale(camera.scale);
    canvas.drawPicture(_structure);

    final stand = activeStand.value;
    if (stand != null) {
      final filter = controller.sectionFilter;
      for (final entry in geometry.shapes.entries) {
        if (entry.key.stand != stand ||
            (filter != null && entry.key.type != filter)) {
          continue;
        }
        canvas.drawPath(
          entry.value,
          _fill..color = StadiumPalette.accent.withValues(alpha: .075),
        );
        canvas.drawPath(
          entry.value,
          _stroke
            ..color = StadiumPalette.accent
            ..strokeWidth = 2.1,
        );
      }
      canvas.drawRRect(
        _standBadges[stand]!,
        _fill..color = StadiumPalette.accent,
      );
      _centerText(
        canvas,
        _activeLabels[stand]!,
        StadiumGeometry.standLabelCenter(stand),
      );
    }
    final showNumbers = camera.scale >= 1.0;
    if (showNumbers) canvas.drawPicture(_rows);

    for (final seat in controller.stadium.seats) {
      final center = seat.worldCenter;
      if (!visible.contains(center)) continue;
      final status = controller.statusOf(seat);
      final focused = controller.focused == seat;
      final visibleThroughFilter = controller.isSeatVisible(
        seat,
        status: status,
      );
      final alpha = visibleThroughFilter ? 1.0 : .19;

      _fill.color = StadiumPalette.status(status).withValues(alpha: alpha);
      canvas.drawCircle(center, Seat.radius, _fill);
      if (status == SeatStatus.available) {
        _stroke
          ..color = StadiumPalette.zoneInk(seat.section.type)
              .withValues(alpha: .8 * alpha)
          ..strokeWidth = 1.15;
        canvas.drawCircle(center, Seat.radius, _stroke);
      }
      if (!visibleThroughFilter) continue;

      if (focused || status == SeatStatus.selected) {
        _stroke
          ..color = focused ? StadiumPalette.ink : StadiumPalette.accent
          ..strokeWidth = 1.35;
        canvas.drawCircle(center, Seat.radius + 2, _stroke);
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
        final numbers = status == SeatStatus.selected
            ? _lightNumbers
            : _darkNumbers;
        _centerText(canvas, numbers[seat.label]!, center);
      } else if (status == SeatStatus.selected) {
        canvas.drawCircle(center, 2.3, _fill..color = StadiumPalette.onDark);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StadiumPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.camera != camera ||
      oldDelegate.geometry != geometry ||
      oldDelegate.activeStand != activeStand;

  void dispose() {
    _structure.dispose();
    _rows.dispose();
    for (final text in [
      ..._lightNumbers.values,
      ..._darkNumbers.values,
      ..._activeLabels.values,
    ]) {
      text.dispose();
    }
  }
}
