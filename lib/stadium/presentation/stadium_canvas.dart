import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/seat_hit_tester.dart';
import '../rendering/stadium_geometry.dart';
import '../rendering/stadium_painter.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';

class StadiumCanvas extends StatefulWidget {
  const StadiumCanvas({
    super.key,
    required this.controller,
    required this.camera,
  });

  static const surfaceKey = Key('stadium-surface');

  final StadiumController controller;
  final CameraController camera;

  @override
  State<StadiumCanvas> createState() => StadiumCanvasState();
}

class StadiumCanvasState extends State<StadiumCanvas>
    with SingleTickerProviderStateMixin {
  late final _painter = StadiumPainter(widget.camera, widget.controller);
  late final _hitTester = SeatHitTester(widget.controller.stadium);
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  )..addListener(_animate);

  CameraPose? _from;
  CameraPose? _to;
  Offset? _previousFocal;
  double _previousScale = 1;

  void _animate() {
    final t = Curves.easeInOutCubic.transform(_motion.value);
    widget.camera.moveTo(_from!.interpolate(_to!, t));
  }

  void _moveTo(CameraPose destination) {
    _from = widget.camera.pose;
    _to = destination;
    _motion.forward(from: 0);
  }

  void reset() => _moveTo(widget.camera.overview);

  void focusSeat(Seat seat) {
    widget.controller.focus(seat);
    _moveTo(CameraPose(seat.worldCenter, 4.7));
  }

  void zoom(double factor) {
    final camera = widget.camera;
    _moveTo(CameraPose(camera.pose.center, camera.zoom * factor));
  }

  void _tap(TapUpDetails details) {
    final point = details.localPosition;
    final controller = widget.controller;
    final camera = widget.camera;
    final seat = _hitTester.at(point, camera, matches: controller.matches);
    if (seat != null) {
      controller.activate(seat);
      return;
    }
    final section = StadiumGeometry.sectionAt(
      controller.stadium,
      camera.toWorld(point),
    );
    if (section != null &&
        camera.zoom < 2.8 &&
        (controller.sectionFilter == null ||
            controller.sectionFilter == section.type)) {
      _moveTo(CameraPose(section.center, 3.4));
    }
  }

  void _start(ScaleStartDetails details) {
    _motion.stop();
    _previousFocal = details.localFocalPoint;
    _previousScale = 1;
  }

  void _update(ScaleUpdateDetails details) {
    final focal = details.localFocalPoint;
    final previous = _previousFocal ?? focal;
    final factor = details.scale > 0 && _previousScale > 0
        ? details.scale / _previousScale
        : 1.0;
    widget.camera.transform(previous, focal, factor);
    _previousFocal = focal;
    _previousScale = details.scale;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      if (widget.camera.viewport != size) {
        _previousFocal = null;
        widget.camera.resize(size);
      }
      return Semantics(
        label:
            'Sơ đồ sân vận động. Kéo để di chuyển, chụm hai ngón để thu phóng.',
        child: Listener(
          onPointerDown: (_) => _motion.stop(),
          child: GestureDetector(
            key: StadiumCanvas.surfaceKey,
            behavior: HitTestBehavior.opaque,
            onTapUp: _tap,
            onScaleStart: _start,
            onScaleUpdate: _update,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _painter,
                size: size,
                isComplex: true,
                willChange: true,
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void dispose() {
    _motion.dispose();
    _painter.dispose();
    super.dispose();
  }
}
