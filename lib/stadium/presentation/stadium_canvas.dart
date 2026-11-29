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
    required this.activeSection,
  });

  static const surfaceKey = Key('stadium-surface');

  final StadiumController controller;
  final CameraController camera;
  final ValueNotifier<StadiumStand?> activeStand;
  final ValueNotifier<StadiumSection?> activeSection;

  @override
  State<StadiumCanvas> createState() => StadiumCanvasState();
}

class StadiumCanvasState extends State<StadiumCanvas>
    with TickerProviderStateMixin {
  late final _geometry = StadiumSectionGeometry(widget.controller.stadium);
  final _painters = <bool, StadiumPainter>{};
  late final _hitTester = SeatHitTester(widget.controller.stadium);
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 410),
  )..addListener(_animate);
  late final _signal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 540),
  );

  CameraPose? _from;
  CameraPose? _to;
  Offset? _previousFocal;
  double _previousScale = 1;
  double _previousRotation = 0;
  int _previousPointerCount = 0;
  Offset? _orbitPivot;
  bool _dragFromCenter = false;

  CameraController get camera => widget.camera;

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
    widget.activeSection.value = null;
    _moveTo(widget.camera.overview);
  }

  void focusStand(StadiumStand stand) {
    final controller = widget.controller;
    final sections = controller.viewedSections(stand, null).toSet();
    final seats = controller.stadium.seats.where(
      (seat) => sections.contains(seat.section),
    );
    if (seats.isEmpty) return;
    if (controller.focused?.section.stand != stand) controller.focus(null);
    widget.activeStand.value = stand;
    widget.activeSection.value = null;
    _moveToSeats(seats, sections, stand: stand);
  }

  void focusSection(StadiumSection section) {
    if (widget.controller.focused?.section != section) {
      widget.controller.focus(null);
    }
    widget.activeStand.value = section.stand;
    widget.activeSection.value = section;
    _moveToSeats(
      widget.controller.stadium.seats.where((seat) => seat.section == section),
      [section],
    );
  }

  void _moveToSeats(
    Iterable<Seat> seats,
    Iterable<StadiumSection> sections, {
    StadiumStand? stand,
  }) {
    final camera = widget.camera;
    if (camera.viewport.isEmpty) return;
    final points = seats.map(
      (seat) => Rect.fromCircle(
        center: camera.rotate(seat.worldCenter),
        radius: Seat.radius + 4,
      ),
    );
    var rect = points.reduce((bounds, seat) => bounds.expandToInclude(seat));
    for (final section in sections) {
      for (final row in [0, StadiumSection.rowLabels.length - 1]) {
        final marker = StadiumGeometry.rowLabelCenter(section, row);
        rect = rect.expandToInclude(
          Rect.fromCircle(
            center: camera.rotate(marker),
            radius: StadiumGeometry.rowLabelRadius + 3,
          ),
        );
      }
      rect = rect.expandToInclude(
        Rect.fromCircle(
          center: camera.rotate(StadiumGeometry.sectionLabelCenter(section)),
          radius: StadiumGeometry.sectionLabelRadius + 3,
        ),
      );
    }
    if (stand != null) {
      final badge = StadiumGeometry.standLabelBounds(stand).inflate(2);
      rect = rect.expandToInclude(camera.rotateUpright(badge));
    }
    final inset = math.min(20.0, camera.viewport.shortestSide * .09);
    final scale = math.min(
      (camera.viewport.width - 2 * inset) / rect.width,
      (camera.viewport.height - 2 * inset) / rect.height,
    );
    final fitScale = camera.scale / camera.zoom;
    final zoom = (scale / fitScale).clamp(1.0, 3.4);
    _moveTo(
      CameraPose(camera.unrotate(rect.center), zoom, angle: camera.angle),
    );
  }

  void focusSeat(Seat seat, {double zoom = 4.7}) {
    widget.controller.focus(seat);
    widget.activeStand.value = seat.section.stand;
    widget.activeSection.value = seat.section;
    _flashSeat();
    _moveTo(CameraPose(seat.worldCenter, zoom, angle: widget.camera.angle));
  }

  void _flashSeat() {
    if (!MediaQuery.disableAnimationsOf(context)) _signal.forward(from: 0);
  }

  void zoom(double factor) {
    final camera = widget.camera;
    final zoom = camera.zoom * factor;
    _moveTo(CameraPose(camera.pose.center, zoom, angle: camera.angle));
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
        _flashSeat();
      }
      controller.activate(seat);
      if (camera.zoom > 1.15) {
        widget.activeStand.value = seat.section.stand;
        widget.activeSection.value = seat.section;
      }
      return;
    }
    for (final stand in StadiumStand.values) {
      final bounds = camera.visibleUprightBounds(
        StadiumGeometry.standLabelBounds(stand),
      );
      if (bounds == null) continue;
      final tapArea = Rect.fromCenter(
        center: bounds.center,
        width: math.max(28, bounds.width),
        height: math.max(28, bounds.height),
      );
      if (tapArea.contains(point)) {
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
    _previousRotation = 0;
    _previousPointerCount = details.pointerCount;
    _beginDrag(details.pointerCount, details.localFocalPoint);
  }

  void _beginDrag(int pointerCount, Offset focal) {
    final camera = widget.camera;
    _orbitPivot = pointerCount == 1 && camera.isOverview
        ? camera.toScreen(widget.controller.stadium.bounds.center)
        : null;
    final pivot = _orbitPivot;
    _dragFromCenter =
        pivot != null && (focal - pivot).distanceSquared < 42 * 42;
  }

  double _orbitDelta(Offset pivot, Offset previous, Offset focal) {
    if (_dragFromCenter) return (focal.dx - previous.dx) * .012;
    final a = previous - pivot;
    final b = focal - pivot;
    if (math.min(a.distanceSquared, b.distanceSquared) < 24 * 24) return 0;
    return math.atan2(a.dx * b.dy - a.dy * b.dx, a.dx * b.dx + a.dy * b.dy);
  }

  void _update(ScaleUpdateDetails details) {
    final focal = details.localFocalPoint;
    final previous = _previousFocal;
    if (details.pointerCount != _previousPointerCount || previous == null) {
      _beginDrag(details.pointerCount, focal);
    } else {
      final pivot = _orbitPivot;
      if (pivot != null) {
        widget.camera.rotateBy(_orbitDelta(pivot, previous, focal));
      } else {
        final factor = details.scale > 0 && _previousScale > 0
            ? details.scale / _previousScale
            : 1.0;
        final twist = details.rotation - _previousRotation;
        widget.camera.transform(
          previous,
          focal,
          factor,
          rotation: details.pointerCount >= 2
              ? math.atan2(math.sin(twist), math.cos(twist))
              : 0,
        );
      }
    }
    _previousFocal = focal;
    _previousScale = details.scale;
    _previousRotation = details.rotation;
    _previousPointerCount = details.pointerCount;
  }

  String get _mapSemanticsLabel {
    final stand = widget.activeStand.value;
    final sections = widget.controller.viewedSections(
      stand,
      widget.activeSection.value,
    );
    return [
      'Sơ đồ sân Trống Đồng',
      if (stand != null) stand.label,
      for (final section in sections) 'Khu ${section.id}',
      'Vuốt quanh sân ở toàn cảnh để xoay. Khi phóng gần, kéo để di chuyển hoặc xoay hai ngón.',
    ].join('. ');
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      if (widget.camera.viewport != size) {
        _previousFocal = null;
        widget.camera.resize(size);
      }
      final theme = Theme.of(context);
      final day = theme.brightness == Brightness.light;
      final painter = _painters.putIfAbsent(
        day,
        () => StadiumPainter(
          widget.camera,
          widget.controller,
          geometry: _geometry,
          activeStand: widget.activeStand,
          activeSection: widget.activeSection,
          signal: _signal,
          day: day,
        ),
      );
      return ListenableBuilder(
        listenable: Listenable.merge([
          widget.controller,
          widget.activeStand,
          widget.activeSection,
        ]),
        builder: (context, child) =>
            Semantics(label: _mapSemanticsLabel, child: child),
        child: Listener(
          onPointerDown: (_) => _motion.stop(),
          child: GestureDetector(
            key: StadiumCanvas.surfaceKey,
            behavior: HitTestBehavior.opaque,
            onTapUp: _tap,
            onScaleStart: _start,
            onScaleUpdate: _update,
            onScaleEnd: (_) {
              if (_orbitPivot == null &&
                  widget.camera.zoom <= CameraController.minZoom + .01) {
                widget.activeStand.value = null;
                widget.activeSection.value = null;
              }
            },
            child: RepaintBoundary(
              child: CustomPaint(
                painter: painter,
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
    _signal.dispose();
    for (final painter in _painters.values) {
      painter.dispose();
    }
    super.dispose();
  }
}
