import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import '../rendering/seat_hit_tester.dart';
import '../rendering/stadium_painter.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';

class StadiumCanvas extends StatefulWidget {
  const StadiumCanvas({
    super.key,
    required this.controller,
    required this.camera,
    required this.activeStand,
  });

  static const surfaceKey = Key('stadium-surface');

  final StadiumController controller;
  final CameraController camera;
  final ValueNotifier<StadiumStand?> activeStand;

  @override
  State<StadiumCanvas> createState() => StadiumCanvasState();
}

class StadiumCanvasState extends State<StadiumCanvas>
    with SingleTickerProviderStateMixin {
  late final _geometry = StadiumSectionGeometry(widget.controller.stadium);
  late final _painter = StadiumPainter(
    widget.camera,
    widget.controller,
    geometry: _geometry,
    activeStand: widget.activeStand,
  );
  late final _hitTester = SeatHitTester(widget.controller.stadium);
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 410),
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
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.stop();
      widget.camera.moveTo(destination);
      return;
    }
    _from = widget.camera.pose;
    _to = destination;
    _motion.forward(from: 0);
  }

  void reset() {
    widget.activeStand.value = null;
    _moveTo(widget.camera.overview);
  }

  void focusStand(StadiumStand stand) {
    final controller = widget.controller;
    final filter = controller.sectionFilter;
    final seats = controller.stadium.seats.where(
      (seat) =>
          seat.section.stand == stand &&
          (filter == null || seat.section.type == filter),
    );
    if (seats.isEmpty) return;
    if (controller.focused?.section.stand != stand) controller.focus(null);
    widget.activeStand.value = stand;
    _moveToSeats(seats);
  }

  void focusSection(StadiumSection section) {
    if (widget.controller.focused?.section != section) {
      widget.controller.focus(null);
    }
    widget.activeStand.value = section.stand;
    _moveToSeats(
      widget.controller.stadium.seats.where((seat) => seat.section == section),
    );
  }

  void _moveToSeats(Iterable<Seat> seats) {
    final camera = widget.camera;
    if (camera.viewport.isEmpty) return;
    final points = seats.map(
      (seat) =>
          Rect.fromCircle(center: seat.worldCenter, radius: Seat.radius + 4),
    );
    final rect = points.reduce((bounds, seat) => bounds.expandToInclude(seat));
    final inset = math.min(20.0, camera.viewport.shortestSide * .09);
    final scale = math.min(
      (camera.viewport.width - 2 * inset) / rect.width,
      (camera.viewport.height - 2 * inset) / rect.height,
    );
    final zoom = scale / (camera.scale / camera.zoom);
    _moveTo(CameraPose(rect.center, zoom.clamp(1.0, 3.4)));
  }

  void focusSeat(Seat seat, {double zoom = 4.7}) {
    widget.controller.focus(seat);
    widget.activeStand.value = seat.section.stand;
    _moveTo(CameraPose(seat.worldCenter, zoom));
  }

  void zoom(double factor) {
    final camera = widget.camera;
    final zoom = camera.zoom * factor;
    if (zoom <= CameraController.minZoom) {
      reset();
    } else {
      _moveTo(CameraPose(camera.pose.center, zoom));
    }
  }

  void _tap(TapUpDetails details) {
    final point = details.localPosition;
    final controller = widget.controller;
    final camera = widget.camera;
    final world = camera.toWorld(point);
    final seat = _hitTester.at(
      point,
      camera,
      matches: controller.isSeatVisible,
    );
    if (seat != null) {
      final status = controller.statusOf(seat);
      if (status == SeatStatus.available || status == SeatStatus.selected) {
        HapticFeedback.selectionClick();
      }
      controller.activate(seat);
      if (camera.zoom > 1.15) widget.activeStand.value = seat.section.stand;
      return;
    }
    for (final stand in StadiumStand.values) {
      if (StadiumGeometry.standLabelBounds(stand).contains(world)) {
        focusStand(stand);
        return;
      }
    }
    final section = _geometry.at(world);
    if (section != null &&
        camera.zoom < 2.8 &&
        (controller.sectionFilter == null ||
            controller.sectionFilter == section.type)) {
      focusSection(section);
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
        label: 'Sơ đồ sân Trống Đồng. Kéo để di chuyển, chụm hai ngón để thu phóng.',
        child: Listener(
          onPointerDown: (_) => _motion.stop(),
          child: GestureDetector(
            key: StadiumCanvas.surfaceKey,
            behavior: HitTestBehavior.opaque,
            onTapUp: _tap,
            onScaleStart: _start,
            onScaleUpdate: _update,
            onScaleEnd: (_) {
              if (widget.camera.zoom <= CameraController.minZoom + .01) {
                widget.activeStand.value = null;
              }
            },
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
