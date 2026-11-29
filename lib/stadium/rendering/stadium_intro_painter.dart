import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:material_ui/material_ui.dart'
    show Animation, Curves, CustomPainter, Listenable;

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import '../state/camera_controller.dart';
import 'stadium_palette.dart';

part 'stadium_architecture.dart';

typedef StadiumMapView = ({Rect viewport, CameraController camera});

/// Perspective eases to the exact orthographic transform of the booking canvas.
class StadiumIntroPainter extends CustomPainter {
  StadiumIntroPainter({
    required this.progress,
    required this.camera,
    required this.day,
    required Stadium stadium,
    required this.resolveStage,
    required this.resolveMap,
  }) : _architecture = _StadiumArchitecture(stadium.sections, day: day),
       super(repaint: Listenable.merge([progress, camera]));

  static const handoff = .24;
  final Animation<double> progress;
  final StadiumIntroCamera camera;
  final bool day;
  final Rect? Function() resolveStage;
  final StadiumMapView? Function() resolveMap;
  final _StadiumArchitecture _architecture;
  final _paint = Paint();
  Picture? _field;
  _StadiumProjection? _lastProjection;
  Vertices? _vertices;

  double get orbit => Curves.easeInOutCubic.transform(
    ((progress.value - handoff) / (1 - handoff)).clamp(0.0, 1.0),
  );

  _StadiumProjection? _view(double orbit, StadiumMapView map) {
    final stage = resolveStage();
    if (stage == null || stage.isEmpty) return null;
    // Near-overhead views reveal more of the stadium's full vertical footprint.
    final modelHeight = math.max(
      555.0,
      820 * math.cos(camera.tilt) + 150 * math.sin(camera.tilt),
    );
    final stageScale = math.min(stage.width / 906, stage.height / modelHeight);
    final angleDelta = camera.turn - map.camera.angle;
    final turn =
        map.camera.angle +
        math.atan2(math.sin(angleDelta), math.cos(angleDelta)) * orbit;
    final scale =
        map.camera.scale * math.pow(stageScale / map.camera.scale, orbit);
    return _StadiumProjection(
      center: Offset.lerp(map.viewport.center, stage.center, orbit)!,
      target: Offset.lerp(
        map.camera.pose.center,
        StadiumGeometry.middle,
        orbit,
      )!,
      scale: scale.toDouble(),
      turn: turn,
      tilt: camera.tilt * orbit,
    );
  }

  Offset? project(Offset point, {double height = 0}) {
    final map = resolveMap();
    return map == null ? null : _view(orbit, map)?.project(point, height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress.value == 0) return;
    final opening = orbit;
    final map = resolveMap();
    if (map == null) return;
    final projection = _view(opening, map);
    if (projection == null) return;
    canvas.save();
    canvas.clipRect(Rect.lerp(map.viewport, Offset.zero & size, opening)!);

    if (_lastProjection != projection) {
      _vertices?.dispose();
      _vertices = _architecture.project(projection);
      _lastProjection = projection;
    }
    canvas.save();
    projection.groundTransform(canvas);
    canvas.drawPicture(_field ??= _recordGround(day));
    canvas.restore();
    canvas.drawVertices(_vertices!, BlendMode.dst, _paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StadiumIntroPainter oldDelegate) => true;

  void dispose() {
    _vertices?.dispose();
    _field?.dispose();
  }

  static Picture _recordGround(bool day) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder, StadiumGeometry.bounds);
    final ink = Paint();
    canvas.drawPath(
      StadiumGeometry.ring(1.186),
      ink..color = day ? const Color(0xFFB8AC91) : const Color(0xFF50483E),
    );
    canvas.drawPath(
      StadiumGeometry.ring(0),
      ink..color = day ? const Color(0xFFB7B698) : const Color(0xFF44564A),
    );
    const pitch = StadiumGeometry.pitch;
    final base = RRect.fromRectAndRadius(pitch, const Radius.circular(5));
    canvas.drawRRect(
      base.inflate(6),
      ink..color = day ? const Color(0xFF778A66) : const Color(0xFF344F3C),
    );
    canvas.save();
    canvas.clipRRect(base);
    final stripe = pitch.width / 10;
    for (var i = 0; i < 10; i++) {
      canvas.drawRect(
        Rect.fromLTWH(pitch.left + stripe * i, pitch.top, stripe, pitch.height),
        ink
          ..color = i.isEven
              ? (day ? const Color(0xFF4F8E4D) : const Color(0xFF368447))
              : (day ? const Color(0xFF62A257) : const Color(0xFF499656)),
      );
    }
    canvas.drawRect(
      pitch,
      ink
        ..shader = Gradient.radial(pitch.center, 164, [
          day ? const Color(0x24FFF8B6) : const Color(0x30FFF8B6),
          day ? const Color(0x6610211B) : const Color(0x5110211B),
        ]),
    );
    ink.shader = null;
    canvas.restore();

    final lines = pitch.deflate(11);
    final mark = ink
      ..color = StadiumPalette.fieldLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRect(lines, mark);
    canvas.drawLine(
      Offset(lines.center.dx, lines.top),
      Offset(lines.center.dx, lines.bottom),
      mark,
    );
    canvas.drawCircle(lines.center, 23, mark);
    for (final side in [lines.left, lines.right]) {
      final towardCenter = side < lines.center.dx ? 1 : -1;
      for (final (width, height) in [(42, 47), (16, 21)]) {
        canvas.drawRect(
          Rect.fromPoints(
            Offset(side, lines.center.dy - height),
            Offset(side + towardCenter * width, lines.center.dy + height),
          ),
          mark,
        );
      }
    }
    return recorder.endRecording();
  }
}

class _StadiumProjection {
  _StadiumProjection({
    required this.center,
    required this.target,
    required this.scale,
    required double turn,
    required double tilt,
  }) : cosTurn = math.cos(turn),
       sinTurn = math.sin(turn),
       cosTilt = math.cos(tilt),
       sinTilt = math.sin(tilt),
       perspective = tilt / 1900;

  final Offset center;
  final Offset target;
  final double scale;
  final double cosTurn;
  final double sinTurn;
  final double cosTilt;
  final double sinTilt;
  final double perspective;

  Offset project(Offset point, double height) {
    final dx = point.dx - target.dx;
    final dy = point.dy - target.dy;
    final x = dx * cosTurn - dy * sinTurn;
    final y = dx * sinTurn + dy * cosTurn;
    final z = height - 73;
    final viewDepth = y * sinTilt + z * cosTilt;
    final factor = scale / (1 - perspective * viewDepth);
    return center + Offset(x, y * cosTilt - z * sinTilt) * factor;
  }

  // A homography for the ground plane keeps the pitch lines on the same mesh.
  void groundTransform(Canvas canvas) {
    const ground = -73.0;
    canvas
      ..translate(center.dx, center.dy)
      ..transform(
        Float64List.fromList([
          scale * cosTurn,
          scale * sinTurn * cosTilt,
          0,
          -perspective * sinTurn * sinTilt,
          -scale * sinTurn,
          scale * cosTurn * cosTilt,
          0,
          -perspective * cosTurn * sinTilt,
          0,
          0,
          1,
          0,
          0,
          -scale * ground * sinTilt,
          0,
          1 - perspective * ground * cosTilt,
        ]),
      )
      ..translate(-target.dx, -target.dy);
  }

  @override
  bool operator ==(Object other) =>
      other is _StadiumProjection &&
      center == other.center &&
      target == other.target &&
      scale == other.scale &&
      sinTurn == other.sinTurn &&
      cosTurn == other.cosTurn &&
      sinTilt == other.sinTilt;

  @override
  int get hashCode =>
      Object.hash(center, target, scale, sinTurn, cosTurn, sinTilt);
}
