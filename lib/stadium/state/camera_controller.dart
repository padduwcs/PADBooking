import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

class CameraController extends ChangeNotifier {
  CameraController(this.bounds);

  static const minZoom = 1.0;
  static const maxZoom = 5.5;
  static const _padding = 16.0;

  final Rect bounds;
  Size _viewport = Size.zero;
  double _fitScale = 1;
  double _scale = 1;
  Offset _offset = Offset.zero;

  Size get viewport => _viewport;
  double get scale => _scale;
  double get zoom => _scale / _fitScale;
  Offset get offset => _offset;
  Offset get viewportCenter => _viewport.center(Offset.zero);
  CameraPose get pose => CameraPose(toWorld(viewportCenter), zoom);
  CameraPose get overview => CameraPose(bounds.center, minZoom);

  Offset toScreen(Offset world) => world * _scale + _offset;
  Offset toWorld(Offset screen) => (screen - _offset) / _scale;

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
    final scale = _fitScale * pose.zoom.clamp(minZoom, maxZoom);
    _update(scale, viewportCenter - pose.center * scale, notify);
  }

  void transform(Offset oldFocal, Offset newFocal, double factor) {
    final anchor = toWorld(oldFocal);
    final scale = _fitScale * (zoom * factor).clamp(minZoom, maxZoom);
    _update(scale, newFocal - anchor * scale, true);
  }

  void _update(double scale, Offset proposed, bool notify) {
    final constrained = Offset(
      _limitAxis(
        proposed.dx,
        bounds.left * scale,
        bounds.right * scale,
        _viewport.width,
      ),
      _limitAxis(
        proposed.dy,
        bounds.top * scale,
        bounds.bottom * scale,
        _viewport.height,
      ),
    );
    if (_scale == scale && _offset == constrained) return;
    _scale = scale;
    _offset = constrained;
    if (notify) notifyListeners();
  }

  double _limitAxis(double shift, double start, double end, double dimension) {
    final padding = math.min(_padding, dimension * .1);
    if (end - start <= dimension - 2 * padding) {
      return (dimension - start - end) / 2;
    }
    return shift.clamp(dimension - padding - end, padding - start);
  }
}

class CameraPose {
  const CameraPose(this.center, this.zoom);
  final Offset center;
  final double zoom;

  CameraPose interpolate(CameraPose other, double progress) => CameraPose(
    Offset.lerp(center, other.center, progress)!,
    lerpDouble(zoom, other.zoom, progress)!,
  );
}
