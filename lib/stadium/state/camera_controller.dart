import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

class StadiumIntroCamera extends ChangeNotifier {
  double _turn = -.659274553571426;
  double _tilt = 1.0048381696428605;

  double get turn => _turn;
  double get tilt => _tilt;

  void drag(Offset delta) {
    final turn = _turn - delta.dx * .011;
    final tilt = (_tilt - delta.dy * .005).clamp(.22, 1.26);
    if (turn == _turn && tilt == _tilt) return;
    _turn = math.atan2(math.sin(turn), math.cos(turn));
    _tilt = tilt;
    notifyListeners();
  }
}

class CameraController extends ChangeNotifier {
  CameraController(
    this.bounds, {
    Iterable<Offset>? footprint,
    Iterable<Rect> uprightBounds = const [],
  }) : _footprint = List.unmodifiable(
         footprint ??
             [
               bounds.topLeft,
               bounds.topRight,
               bounds.bottomRight,
               bounds.bottomLeft,
             ],
       ),
       _uprightBounds = List.unmodifiable(uprightBounds),
       _turnedBounds = bounds {
    _updateTurnedBounds();
  }

  static const minZoom = 1.0;
  static const maxZoom = 5.5;
  static const _padding = 16.0;

  final Rect bounds;
  final List<Offset> _footprint;
  final List<Rect> _uprightBounds;
  Size _viewport = Size.zero;
  double _fitScale = 1;
  double _scale = 1;
  Offset _offset = Offset.zero;
  Rect _turnedBounds;
  double _angle = 0;
  double _cos = 1;
  double _sin = 0;

  Size get viewport => _viewport;
  double get scale => _scale;
  double get zoom => _scale / _fitScale;
  Offset get offset => _offset;
  double get angle => _angle;
  bool get isOverview => zoom <= 1.08;
  Offset get viewportCenter => _viewport.center(Offset.zero);
  CameraPose get pose =>
      CameraPose(toWorld(viewportCenter), zoom, angle: _angle);
  CameraPose get overview => CameraPose(bounds.center, minZoom);

  Offset rotate(Offset point) => Offset(
    point.dx * _cos - point.dy * _sin,
    point.dx * _sin + point.dy * _cos,
  );

  Offset unrotate(Offset point) => Offset(
    point.dx * _cos + point.dy * _sin,
    point.dy * _cos - point.dx * _sin,
  );

  Rect rotateUpright(Rect rect) =>
      rect.shift(rotate(rect.center) - rect.center);

  Offset toScreen(Offset world) => rotate(world) * _scale + _offset;
  Offset toWorld(Offset screen) => unrotate((screen - _offset) / _scale);

  Rect? visibleUprightBounds(Rect world) {
    final screen = Rect.fromCenter(
      center: toScreen(world.center),
      width: world.width * scale,
      height: world.height * scale,
    );
    final frame = (Offset.zero & viewport).deflate(1);
    return frame.contains(screen.topLeft) && frame.contains(screen.bottomRight)
        ? screen
        : null;
  }

  Rect get visibleWorld {
    final screen = Offset.zero & _viewport;
    return Rect.fromPoints(
      toWorld(screen.topLeft),
      toWorld(screen.bottomRight),
    ).expandToInclude(
      Rect.fromPoints(toWorld(screen.topRight), toWorld(screen.bottomLeft)),
    );
  }

  // Layout will repaint the canvas after a size change.
  void resize(Size size) {
    if (size == _viewport || size.isEmpty) return;
    final previousPose = _viewport.isEmpty ? overview : pose;
    _viewport = size;
    final padding = math.min(_padding, size.shortestSide * .1);
    _fitScale = math.min(
      (size.width - padding * 2) / bounds.width,
      (size.height - padding * 2) / bounds.height,
    );
    moveTo(previousPose, notify: false);
  }

  void moveTo(CameraPose pose, {bool notify = true}) {
    final turned = _setAngle(pose.angle);
    final scale = _fitScale * pose.zoom.clamp(minZoom, maxZoom);
    _update(
      scale,
      viewportCenter - rotate(pose.center) * scale,
      notify,
      turned: turned,
    );
  }

  void rotateBy(double delta) {
    if (_viewport.isEmpty || delta == 0) return;
    final current = pose;
    moveTo(
      CameraPose(current.center, current.zoom, angle: current.angle + delta),
    );
  }

  void transform(
    Offset oldFocal,
    Offset newFocal,
    double factor, {
    double rotation = 0,
  }) {
    final anchor = toWorld(oldFocal);
    final scale = _fitScale * (zoom * factor).clamp(minZoom, maxZoom);
    final turned = rotation != 0 && _setAngle(_angle + rotation);
    _update(scale, newFocal - rotate(anchor) * scale, true, turned: turned);
  }

  bool _setAngle(double radians) {
    final normalized = math.atan2(math.sin(radians), math.cos(radians));
    final angle = normalized.abs() < 1e-10 ? 0.0 : normalized;
    if (_angle == angle) return false;
    _angle = angle;
    _cos = math.cos(angle);
    _sin = math.sin(angle);
    _updateTurnedBounds();
    return true;
  }

  void _updateTurnedBounds() {
    var left = double.infinity;
    var top = double.infinity;
    var right = double.negativeInfinity;
    var bottom = double.negativeInfinity;
    for (final point in _footprint) {
      final turned = rotate(point);
      left = math.min(left, turned.dx);
      top = math.min(top, turned.dy);
      right = math.max(right, turned.dx);
      bottom = math.max(bottom, turned.dy);
    }
    for (final badge in _uprightBounds) {
      final turned = rotateUpright(badge);
      left = math.min(left, turned.left);
      top = math.min(top, turned.top);
      right = math.max(right, turned.right);
      bottom = math.max(bottom, turned.bottom);
    }
    _turnedBounds = Rect.fromLTRB(left, top, right, bottom);
  }

  void _update(
    double scale,
    Offset proposed,
    bool notify, {
    bool turned = false,
  }) {
    final constrained = Offset(
      _limitAxis(
        proposed.dx,
        _turnedBounds.left * scale,
        _turnedBounds.right * scale,
        _viewport.width,
      ),
      _limitAxis(
        proposed.dy,
        _turnedBounds.top * scale,
        _turnedBounds.bottom * scale,
        _viewport.height,
      ),
    );
    if (!turned && _scale == scale && _offset == constrained) return;
    _scale = scale;
    _offset = constrained;
    if (notify) notifyListeners();
  }

  double _limitAxis(double shift, double start, double end, double dimension) {
    final padding = math.min(_padding, dimension * .1);
    final minShift = dimension - padding - end;
    final maxShift = padding - start;
    if (minShift >= maxShift) {
      return (dimension - start - end) / 2;
    }
    return shift.clamp(minShift, maxShift);
  }
}

class CameraPose {
  const CameraPose(this.center, this.zoom, {this.angle = 0});
  final Offset center;
  final double zoom;
  final double angle;

  CameraPose interpolate(CameraPose other, double progress) {
    final turn = other.angle - angle;
    return CameraPose(
      Offset.lerp(center, other.center, progress)!,
      lerpDouble(zoom, other.zoom, progress)!,
      angle: angle + math.atan2(math.sin(turn), math.cos(turn)) * progress,
    );
  }
}
