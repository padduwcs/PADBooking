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
    required this.activeSection,
  }) : super(repaint: Listenable.merge([camera, controller, activeSection])) {
    _structure = _record(_drawStructure);
    _rows = _record(_drawRows);
    for (var number = 1; number <= 5; number++) {
      final label = '0$number';
      _lightNumbers[label] = _text(label, 7.2, StadiumPalette.onDark);
      _darkNumbers[label] = _text(label, 7.2, StadiumPalette.ink);
    }
  }

  final CameraController camera;
  final StadiumController controller;
  final StadiumSectionGeometry geometry;
  final ValueListenable<StadiumSection?> activeSection;
  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _lightNumbers = <String, TextPainter>{};
  final _darkNumbers = <String, TextPainter>{};
  late final ui.Picture _structure;
  late final ui.Picture _rows;

  ui.Picture _record(void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder, controller.stadium.bounds));
    return recorder.endRecording();
  }

  void _drawStructure(Canvas canvas) {
    final perimeter = StadiumGeometry.ring(1.25);
    canvas.drawPath(perimeter, _fill..color = const Color(0xFFE0D4C1));
    canvas.drawPath(
      perimeter,
      _stroke
        ..color = StadiumPalette.bronze
        ..strokeWidth = 1.8,
    );
    canvas.drawPath(
      StadiumGeometry.ring(1.205),
      _stroke
        ..color = const Color(0xFFB69A7B)
        ..strokeWidth = 1,
    );
    canvas.drawPath(
      StadiumGeometry.ring(1.055),
      _fill..color = StadiumPalette.paper,
    );
    canvas.drawPath(
      StadiumGeometry.ring(1.055),
      _stroke
        ..color = const Color(0xFFB69A7B)
        ..strokeWidth = 1.25,
    );

    // The short incised strokes echo a bronze drum's bands.
    _stroke
      ..color = const Color(0xFFAD9276)
      ..strokeWidth = 1.15;
    for (var tick = 0; tick < 96; tick++) {
      final angle = tick * math.pi / 48;
      if (tick % 12 <= 1 || tick % 12 == 11) continue;
      canvas.drawLine(
        StadiumGeometry.ringPoint(angle, 1.09),
        StadiumGeometry.ringPoint(angle, 1.18),
        _stroke,
      );
    }

    canvas.drawPath(
      StadiumGeometry.ring(-.065),
      _fill..color = const Color(0xFFE9E3D5),
    );
    canvas.drawPath(
      StadiumGeometry.ring(-.065),
      _stroke
        ..color = const Color(0xFFD0C8B8)
        ..strokeWidth = 1.25,
    );
    _drawPitch(canvas);

    for (final entry in geometry.shapes.entries) {
      final section = entry.key;
      final ink = StadiumPalette.zoneInk(section.type);
      canvas.drawPath(
        entry.value,
        _fill..color = StadiumPalette.zone(section.type),
      );
      canvas.drawPath(
        entry.value,
        _stroke
          ..color = ink.withValues(alpha: .58)
          ..strokeWidth = 1.15,
      );
      _stroke
        ..color = ink.withValues(alpha: .28)
        ..strokeWidth = .85;
      for (var row = 0; row < 4; row++) {
        final half = StadiumGeometry.halfSectionAngle - .021;
        canvas.drawPath(
          StadiumGeometry.arc(
            section.angle - half,
            half * 2,
            StadiumGeometry.rowDepth(row) + .095,
          ),
          _stroke,
        );
      }
      final label = _text(section.id, 19, StadiumPalette.ink);
      _centerText(canvas, label, StadiumGeometry.labelCenter(section));
      label.dispose();
    }
  }

  void _drawPitch(Canvas canvas) {
    const pitch = StadiumGeometry.pitch;
    final base = RRect.fromRectAndRadius(pitch, const Radius.circular(5));
    canvas.drawRRect(base.inflate(9), _fill..color = const Color(0xFFC8D1BA));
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
        _centerText(
          canvas,
          text,
          StadiumGeometry.ringPoint(
            section.angle - .322,
            StadiumGeometry.rowDepth(row),
          ),
        );
      }
      text.dispose();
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

    final section = activeSection.value;
    if (section != null) {
      final outline = geometry.shapes[section]!;
      canvas.drawPath(outline, _fill..color = const Color(0x11993F20));
      canvas.drawPath(
        outline,
        _stroke
          ..color = StadiumPalette.accent
          ..strokeWidth = 2.1,
      );
    }
    final showNumbers = camera.scale >= 1.36;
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
      oldDelegate.activeSection != activeSection;

  void dispose() {
    _structure.dispose();
    _rows.dispose();
    for (final number in [..._lightNumbers.values, ..._darkNumbers.values]) {
      number.dispose();
    }
  }
}
