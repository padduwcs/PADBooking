import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';
import 'stadium_geometry.dart';
import 'stadium_palette.dart';

class StadiumPainter extends CustomPainter {
  StadiumPainter(
    this.camera,
    this.controller, {
    required this.pulse,
    required this.activeSection,
  }) : super(
         repaint: Listenable.merge([camera, controller, pulse, activeSection]),
       ) {
    _structure = _record(_drawStructure);
    _labels = _record(_drawSectionLabels);
    _rows = _record(_drawRows);
    for (final number in ['01', '02', '03', '04', '05']) {
      _whiteNumbers[number] = _text(number, 7.7, Colors.white);
      _darkNumbers[number] = _text(number, 7.7, StadiumPalette.ink);
    }
  }

  final CameraController camera;
  final StadiumController controller;
  final Animation<double> pulse;
  final ValueListenable<StadiumSection?> activeSection;
  final _fill = Paint()..isAntiAlias = true;
  final _stroke = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _whiteNumbers = <String, TextPainter>{};
  final _darkNumbers = <String, TextPainter>{};
  late final ui.Picture _structure;
  late final ui.Picture _labels;
  late final ui.Picture _rows;

  ui.Picture _record(void Function(Canvas) draw) {
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder, controller.stadium.bounds.inflate(12)));
    return recorder.endRecording();
  }

  void _drawStructure(Canvas canvas) {
    final stadium = controller.stadium;
    final outline = Path()
      ..moveTo(277, 24)
      ..lineTo(443, 24)
      ..quadraticBezierTo(494, 23, 540, 53)
      ..lineTo(646, 129)
      ..quadraticBezierTo(704, 169, 704, 235)
      ..lineTo(704, 425)
      ..quadraticBezierTo(704, 491, 646, 531)
      ..lineTo(540, 607)
      ..quadraticBezierTo(494, 637, 443, 636)
      ..lineTo(277, 636)
      ..quadraticBezierTo(226, 637, 180, 607)
      ..lineTo(74, 531)
      ..quadraticBezierTo(16, 491, 16, 425)
      ..lineTo(16, 235)
      ..quadraticBezierTo(16, 169, 74, 129)
      ..lineTo(180, 53)
      ..quadraticBezierTo(226, 23, 277, 24)
      ..close();

    canvas.drawShadow(outline, const Color(0xFF233E86), 13, true);
    _fill.color = const Color(0xFF93A9D8);
    canvas.drawPath(outline.shift(const Offset(0, 10)), _fill);
    _fill.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFFFF), Color(0xFFF4F8FF), Color(0xFFDBE6F8)],
    ).createShader(stadium.bounds);
    canvas.drawPath(outline, _fill);
    _fill.shader = null;
    _stroke
      ..color = const Color(0xFFB5C7E8)
      ..strokeWidth = 2.5;
    canvas.drawPath(outline, _stroke);
    canvas.save();
    canvas.translate(360, 330);
    canvas.scale(.954, .937);
    canvas.translate(-360, -330);
    _stroke
      ..color = const Color(0xFFD0DEF5)
      ..strokeWidth = 3.5;
    canvas.drawPath(outline, _stroke);
    canvas.restore();

    final deck = RRect.fromRectAndRadius(
      const Rect.fromLTRB(179, 196, 541, 464),
      const Radius.circular(37),
    );
    _fill.color = const Color(0xFFE2EAF8);
    canvas.drawRRect(deck, _fill);
    _stroke
      ..color = const Color(0xFFB7CBE6)
      ..strokeWidth = 2;
    canvas.drawRRect(deck.deflate(10), _stroke);
    _drawPitch(canvas);

    final sectionShape = StadiumGeometry.sectionShape;
    for (final section in stadium.sections) {
      _inSection(canvas, section, () {
        final ink = StadiumPalette.zoneInk(section.type);
        final zone = StadiumPalette.zone(section.type);
        _fill.color = ink.withValues(alpha: .18);
        canvas.drawRRect(sectionShape.shift(const Offset(0, 5)), _fill);
        _fill.color = Colors.white;
        _fill.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [zone, Color.lerp(zone, ink, .12)!],
        ).createShader(sectionShape.outerRect);
        canvas.drawRRect(sectionShape, _fill);
        _fill.shader = null;
        _fill.color = Colors.white.withValues(alpha: .48);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(-66, -63, 66, -45),
            const Radius.circular(5),
          ),
          _fill,
        );
        _stroke
          ..color = ink.withValues(alpha: .25)
          ..strokeWidth = 1.3;
        canvas.drawRRect(sectionShape, _stroke);
        _stroke
          ..color = Colors.white.withValues(alpha: .86)
          ..strokeWidth = 1.5;
        canvas.drawLine(const Offset(-65, -45), const Offset(65, -45), _stroke);
        _stroke.color = ink.withValues(alpha: .13);
        for (var row = 0; row < 4; row++) {
          final y = -22.5 + row * 21;
          canvas.drawLine(Offset(-64, y), Offset(64, y), _stroke);
        }
      });
    }
  }

  void _drawPitch(Canvas canvas) {
    const pitch = StadiumGeometry.pitch;
    final grass = RRect.fromRectAndRadius(pitch, const Radius.circular(12));
    _fill.color = const Color(0xFF123A45);
    canvas.drawRRect(grass.inflate(5).shift(const Offset(0, 2)), _fill);
    canvas.save();
    canvas.clipRRect(grass);
    for (var stripe = 0; stripe < 10; stripe++) {
      _fill.color = stripe.isEven
          ? const Color(0xFF179777)
          : const Color(0xFF217E6B);
      canvas.drawRect(
        Rect.fromLTWH(pitch.left + stripe * 30, pitch.top, 30, pitch.height),
        _fill,
      );
    }
    _fill.shader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0x3BA6FAE2), Color(0x00000000), Color(0x44143E58)],
    ).createShader(pitch);
    canvas.drawRect(pitch, _fill);
    _fill.shader = null;
    canvas.restore();

    final lines = pitch.deflate(12);
    _stroke
      ..strokeWidth = 1.9
      ..color = const Color(0xFFD3F3DE);
    canvas.drawRect(lines, _stroke);
    canvas.drawLine(Offset(360, lines.top), Offset(360, lines.bottom), _stroke);
    canvas.drawCircle(StadiumGeometry.middle, 29, _stroke);
    _fill.color = _stroke.color;
    canvas.drawCircle(StadiumGeometry.middle, 2.5, _fill);
    for (final side in [-1, 1]) {
      final edge = side == -1 ? lines.left : lines.right;
      canvas.drawRect(
        Rect.fromPoints(Offset(edge, 282), Offset(edge - side * 43, 378)),
        _stroke,
      );
      canvas.drawRect(
        Rect.fromPoints(Offset(edge, 307), Offset(edge - side * 16, 353)),
        _stroke,
      );
      canvas.drawCircle(Offset(edge - side * 31, 330), 2, _fill);
      canvas.drawRect(
        Rect.fromPoints(Offset(edge, 312), Offset(edge + side * 8, 348)),
        _stroke,
      );
      for (final y in [lines.top, lines.bottom]) {
        canvas.drawCircle(Offset(edge, y), 2, _fill);
      }
    }
  }

  void _drawSectionLabels(Canvas canvas) {
    for (final section in controller.stadium.sections) {
      final text = _text(
        '${section.id}  ·  ${section.type.label.toUpperCase()}',
        15,
        StadiumPalette.zoneInk(section.type),
      );
      _inSection(canvas, section, () {
        _centerText(canvas, text, const Offset(0, -55));
      });
      text.dispose();
    }
  }

  void _drawRows(Canvas canvas) {
    for (var index = 0; index < 5; index++) {
      final text = _text('ABCDE'[index], 7, StadiumPalette.muted);
      for (final section in controller.stadium.sections) {
        _centerText(
          canvas,
          text,
          section.toWorld(Offset(-68, -33 + index * 21)),
        );
      }
      text.dispose();
    }
  }

  void _inSection(Canvas canvas, StadiumSection section, VoidCallback draw) {
    canvas.save();
    canvas.translate(section.center.dx, section.center.dy);
    canvas.rotate(section.angle);
    draw();
    canvas.restore();
  }

  TextPainter _text(String label, double size, Color color) => TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w800,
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
    canvas.drawPicture(_labels);
    final section = activeSection.value;
    if (section != null && camera.zoom > 1.05) {
      _inSection(canvas, section, () {
        _stroke
          ..color = StadiumPalette.blue.withValues(alpha: .65)
          ..strokeWidth = 1.65;
        canvas.drawRRect(StadiumGeometry.sectionShape.inflate(3.5), _stroke);
      });
    }
    final showNumbers = camera.scale >= 1.5;
    if (showNumbers) canvas.drawPicture(_rows);

    for (final seat in controller.stadium.seats) {
      final center = seat.worldCenter;
      if (!visible.contains(center)) continue;
      final status = controller.statusOf(seat);
      final focused = controller.focused == seat;
      final matches = controller.matches(seat);
      final alpha = matches || focused ? 1.0 : .17;
      final color = StadiumPalette.status(status);
      final progress = pulse.value;
      if (focused && status == SeatStatus.selected && progress < 1) {
        final radius =
            Seat.radius + 3 + Curves.easeOutCubic.transform(progress) * 12;
        _stroke
          ..color = StadiumPalette.blue.withValues(alpha: (1 - progress) * .6)
          ..strokeWidth = 2;
        canvas.drawCircle(center, radius, _stroke);
      }
      if (status == SeatStatus.selected || focused) {
        _fill.color = (focused ? Colors.white : color).withValues(
          alpha: alpha * .29,
        );
        canvas.drawCircle(center, Seat.radius + 3.1, _fill);
        _stroke
          ..color = (focused ? StadiumPalette.ink : color).withValues(
            alpha: alpha,
          )
          ..strokeWidth = focused ? 1.5 : 1.2;
        canvas.drawCircle(center, Seat.radius + 2.15, _stroke);
      }
      _fill.color = color.withValues(alpha: alpha);
      canvas.drawCircle(center, Seat.radius, _fill);
      if (!matches && !focused) continue;
      if (status == SeatStatus.locked) {
        _stroke
          ..color = Colors.white
          ..strokeWidth = 1.4;
        const d = Offset(2.6, 2.6);
        const opposite = Offset(2.6, -2.6);
        canvas.drawLine(center - d, center + d, _stroke);
        canvas.drawLine(center - opposite, center + opposite, _stroke);
      } else if (showNumbers) {
        final numbers = status == SeatStatus.selected
            ? _whiteNumbers
            : _darkNumbers;
        _centerText(canvas, numbers[seat.label]!, center);
      } else if (status == SeatStatus.selected) {
        _fill.color = Colors.white;
        canvas.drawCircle(center, 2.65, _fill);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StadiumPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.camera != camera ||
      oldDelegate.pulse != pulse ||
      oldDelegate.activeSection != activeSection;

  void dispose() {
    _structure.dispose();
    _labels.dispose();
    _rows.dispose();
    for (final number in [..._whiteNumbers.values, ..._darkNumbers.values]) {
      number.dispose();
    }
  }
}
