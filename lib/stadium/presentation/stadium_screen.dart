import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import '../rendering/venue_backdrop.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';
import 'booking_sheet.dart';
import 'brand_header.dart';
import 'currency.dart';
import 'stadium_canvas.dart';
import 'stadium_filters.dart';
import 'stadium_title.dart';
import 'stadium_quick_actions.dart';

class StadiumScreen extends StatefulWidget {
  const StadiumScreen({
    super.key,
    required this.stadium,
    required this.canvasKey,
    required this.titleAnchor,
    required this.brandAnchor,
    required this.showIdentity,
    required this.onToggleAppearance,
    required this.onOpenIntro,
  });

  final Stadium stadium;
  final GlobalKey<StadiumCanvasState> canvasKey;
  final GlobalKey titleAnchor;
  final GlobalKey brandAnchor;
  final bool showIdentity;
  final VoidCallback onToggleAppearance;
  final VoidCallback onOpenIntro;

  @override
  State<StadiumScreen> createState() => _StadiumScreenState();
}

class _StadiumScreenState extends State<StadiumScreen> with RestorationMixin {
  GlobalKey<StadiumCanvasState> get _canvas => widget.canvasKey;
  final _savedBooking = RestorableString('');
  final _expanded = RestorableBool(false);
  final _activeStand = ValueNotifier<StadiumStand?>(null);
  final _activeSection = ValueNotifier<StadiumSection?>(null);
  late final _controller = StadiumController(widget.stadium);
  late final _camera = CameraController(
    _controller.stadium.bounds,
    footprint: StadiumGeometry.cameraFootprint,
    uprightBounds: StadiumStand.values.map(StadiumGeometry.standLabelBounds),
  );

  @override
  String get restorationId => 'stadium-screen';

  void _saveBooking() {
    _savedBooking.value = _controller.restorationState;
    final stand = _activeStand.value;
    final filter = _controller.sectionFilter;
    final section = _activeSection.value;
    if (section != null &&
        filter != null &&
        section.type != filter &&
        _controller.focused?.section != section) {
      _activeSection.value = null;
    }
    if (stand != null &&
        filter != null &&
        _controller.focused?.section.stand != stand &&
        !_controller.stadium.sections.any(
          (section) => section.stand == stand && section.type == filter,
        )) {
      _activeStand.value = null;
    }
  }

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_savedBooking, 'booking');
    registerForRestoration(_expanded, 'expanded');
    _controller.restore(_savedBooking.value);
    if (initialRestore) _controller.addListener(_saveBooking);
  }

  void _confirm() {
    final receipt = _controller.confirmBooking();
    if (receipt == null) return;
    HapticFeedback.lightImpact();
    setState(() => _expanded.value = false);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        icon: Icon(
          Icons.check_circle_outline_rounded,
          size: 38,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('Đặt vé thành công'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Đã đặt ${receipt.count} vị trí'),
                    Text(
                      formatPrice(receipt.total),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Đây là giao dịch giả lập.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Xong'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickSection() async {
    final section = await pickStadiumSection(context, _controller);
    if (!mounted || section == null) return;
    _canvas.currentState?.focusSection(section);
  }

  Future<void> _findSeats() async {
    final seats = await pickAdjacentSeats(context, _controller);
    if (!mounted || seats == null || !_controller.selectAvailableGroup(seats)) {
      return;
    }
    HapticFeedback.selectionClick();
    _canvas.currentState?.focusSeat(_controller.focused!, zoom: 4.1);
  }

  BookingSheet _booking(double expandedHeight) => BookingSheet(
    controller: _controller,
    expanded: _expanded.value,
    expandedHeight: expandedHeight,
    onExpanded: (value) => setState(() => _expanded.value = value),
    onFocus: (seat) => _canvas.currentState?.focusSeat(seat),
    onConfirm: _confirm,
  );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      statusBarBrightness: Theme.of(context).brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
    child: Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const VenueBackdrop(intro: false),
          LayoutBuilder(
            builder: (context, constraints) {
              final safe = MediaQuery.paddingOf(context);
              final width = constraints.maxWidth - safe.horizontal;
              final height = constraints.maxHeight - safe.vertical;
              final wide = width > height;
              final footerSpace =
                  !_expanded.value &&
                      MediaQuery.textScalerOf(context).scale(12) <= 15
                  ? ((height - width * 1.38) * .125).clamp(0.0, 45.0)
                  : 0.0;
              final filters = StadiumFilters(
                controller: _controller,
                onPickSection: _pickSection,
                onFindSeats: _findSeats,
                onToggleAppearance: widget.onToggleAppearance,
              );
              final map = _MapPanel(
                canvas: _canvas,
                controller: _controller,
                camera: _camera,
                activeStand: _activeStand,
                activeSection: _activeSection,
                titleAnchor: widget.titleAnchor,
                showTitle: widget.showIdentity,
                showFilterStatus: !wide,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BrandHeader(
                    actions: filters,
                    onOpenIntro: widget.onOpenIntro,
                    anchor: widget.brandAnchor,
                    visible: widget.showIdentity,
                  ),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: wide
                          ? Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                4,
                                0,
                                12,
                                8,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: map),
                                  const SizedBox(width: 12),
                                  SizedBox(
                                    width: math.min(360, width * .41),
                                    child: Column(
                                      children: [
                                        _MapFilterStatus(
                                          controller: _controller,
                                        ),
                                        Expanded(
                                          child: LayoutBuilder(
                                            builder: (context, space) => Align(
                                              alignment: AlignmentDirectional
                                                  .bottomEnd,
                                              child: _booking(space.maxHeight),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: map),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    16,
                                    footerSpace > 0 ? 17 : 8,
                                    16,
                                    8 + footerSpace,
                                  ),
                                  child: _booking(math.min(320, height * .38)),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    _camera.dispose();
    _savedBooking.dispose();
    _expanded.dispose();
    _activeStand.dispose();
    _activeSection.dispose();
    super.dispose();
  }
}

class _MapPanel extends StatelessWidget {
  const _MapPanel({
    required this.canvas,
    required this.controller,
    required this.camera,
    required this.activeStand,
    required this.activeSection,
    required this.titleAnchor,
    required this.showTitle,
    required this.showFilterStatus,
  });

  final GlobalKey<StadiumCanvasState> canvas;
  final StadiumController controller;
  final CameraController camera;
  final ValueNotifier<StadiumStand?> activeStand;
  final ValueNotifier<StadiumSection?> activeSection;
  final GlobalKey titleAnchor;
  final bool showTitle;
  final bool showFilterStatus;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) {
      final extraHeight = space.maxHeight - space.maxWidth;
      final guideFontSize = MediaQuery.textScalerOf(context).scale(12);
      final insetGuide = extraHeight >= 160 && guideFontSize <= 15;
      final reserveGuide = !insetGuide && guideFontSize <= 16;
      final titleInset = insetGuide
          ? (extraHeight * .07).clamp(9.0, 17.0)
          : 8.0;
      final standGuide = ListenableBuilder(
        listenable: Listenable.merge([camera, controller, activeStand]),
        child: insetGuide
            ? const _StandGuide()
            : const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _StandGuide(),
              ),
        builder: (context, guide) => Visibility(
          visible:
              camera.isOverview &&
              activeStand.value == null &&
              !controller.hasFilter &&
              controller.focused == null,
          maintainSize: reserveGuide,
          maintainAnimation: reserveGuide,
          maintainState: reserveGuide,
          child: guide!,
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              titleInset,
              14,
              insetGuide ? 5 : 3,
            ),
            child: StadiumTitle(
              nameSize: space.maxHeight < 380 ? 34 : 51,
              anchor: titleAnchor,
              visible: showTitle,
            ),
          ),
          if (showFilterStatus) _MapFilterStatus(controller: controller),
          Expanded(
            child: LayoutBuilder(
              builder: (context, frame) {
                final spareHeight = frame.maxHeight - frame.maxWidth;
                // Leave room under the overview for its guide.
                final mapInset = insetGuide
                    ? (spareHeight - 59).clamp(0.0, 68.0)
                    : 0.0;
                return Stack(
                  children: [
                    Positioned.fill(
                      bottom: mapInset,
                      child: ListenableBuilder(
                        listenable: camera,
                        child: StadiumCanvas(
                          key: canvas,
                          camera: camera,
                          controller: controller,
                          activeStand: activeStand,
                          activeSection: activeSection,
                        ),
                        builder: (context, canvas) {
                          final closeUp = ((camera.zoom - 1.08) / .42).clamp(
                            0.0,
                            1.0,
                          );
                          // Split the spare space above and below an enlarged map.
                          // The canvas keeps its size throughout the gesture.
                          return Transform.translate(
                            offset: Offset(
                              0,
                              mapInset * .5 * Curves.easeOut.transform(closeUp),
                            ),
                            child: canvas,
                          );
                        },
                      ),
                    ),
                    if (insetGuide)
                      Positioned(
                        bottom: math.max(0, (spareHeight + mapInset) / 2 - 34),
                        left: 12,
                        right: 12,
                        child: IgnorePointer(child: standGuide),
                      ),
                  ],
                );
              },
            ),
          ),
          if (!insetGuide) standGuide,
          _MapToolbar(canvas: canvas, roomy: insetGuide),
        ],
      );
    },
  );
}

class _MapFilterStatus extends StatelessWidget {
  const _MapFilterStatus({required this.controller});

  final StadiumController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      if (!controller.hasFilter) return const SizedBox.shrink();
      final colors = Theme.of(context).colorScheme;
      final status = controller.statusFilter;
      final focused = controller.focused;
      final outside = focused != null && !controller.matches(focused);
      final matches = controller.matchingCount;
      final title = outside
          ? 'Vị trí ngoài bộ lọc'
          : matches == 0
          ? 'Không có vị trí phù hợp'
          : 'Kết quả lọc';
      final criteria = [
        if (controller.sectionFilter case final type?) type.label,
        if (status != null) status.label,
      ];
      final subtitle =
          '${outside ? '${focused.id} · ' : ''}$matches kết quả · ${criteria.join(' · ')}';

      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 12, 4),
        child: Row(
          spacing: 6,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: controller.clearFilters,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                minimumSize: const Size(44, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Xóa lọc'),
            ),
          ],
        ),
      );
    },
  );
}

class _StandGuide extends StatelessWidget {
  const _StandGuide();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final large = MediaQuery.textScalerOf(context).scale(12) > 16;
    final night = colors.brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(18));
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: night
                ? const [Color(0xFF233C2E), Color(0xFF102A20)]
                : [colors.surface, colors.surfaceContainerHighest],
          ),
          borderRadius: radius,
        ),
        child: CustomPaint(
          painter: _MapToolbarFinish(
            edge: colors.outline.withValues(alpha: .45),
            glint: colors.primary,
            night: night,
            radius: radius,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(Icons.touch_app_outlined, size: 16, color: colors.primary),
                Flexible(
                  child: Text(
                    large ? 'Chạm A–D' : 'Chạm A–D để chọn khán đài',
                    semanticsLabel: 'Chạm A–D để chọn khán đài',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapToolbar extends StatelessWidget {
  const _MapToolbar({required this.canvas, required this.roomy});

  final GlobalKey<StadiumCanvasState> canvas;
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final night = colors.brightness == Brightness.dark;
    final divide = colors.outline.withValues(alpha: night ? .54 : .32);
    const radius = BorderRadius.all(Radius.circular(20));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomCenter,
            colors: night
                ? const [
                    Color(0xFF254136),
                    Color(0xFF183429),
                    Color(0xFF0B261E),
                  ]
                : [colors.surfaceContainerHighest, colors.surface],
          ),
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: night ? .21 : .08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: CustomPaint(
          painter: _MapToolbarFinish(
            edge: divide,
            glint: night ? const Color(0xFFFFD899) : colors.primary,
            night: night,
            radius: radius,
          ),
          child: LayoutBuilder(
            builder: (context, space) {
              final textScale = MediaQuery.textScalerOf(context).scale(11) / 11;
              final sideBySide = space.maxWidth >= 134 + 140 * textScale;
              final controls = Material(
                type: MaterialType.transparency,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      top: 4,
                      bottom: 4,
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: night
                                ? const [
                                    Color(0xFF325440),
                                    Color(0xFF214433),
                                    Color(0xFF103025),
                                  ]
                                : [
                                    colors.surface,
                                    colors.surfaceContainerHighest,
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: Color.lerp(divide, colors.primary, .24)!,
                            width: .8,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _button(
                          'Thu nhỏ',
                          Icons.remove_rounded,
                          () => canvas.currentState?.zoom(1 / 1.45),
                        ),
                        _separator(divide, 14),
                        _button(
                          'Phóng to',
                          Icons.add_rounded,
                          () => canvas.currentState?.zoom(1.45),
                        ),
                        _separator(divide, 14),
                        _button(
                          'Đặt lại góc nhìn',
                          Icons.fit_screen_outlined,
                          () => canvas.currentState?.reset(),
                        ),
                      ],
                    ),
                  ],
                ),
              );
              if (!sideBySide) {
                return Column(
                  spacing: 2,
                  children: [const StadiumLegend(), controls],
                );
              }
              final inset = roomy ? 11.0 : 6.0;
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: roomy ? 9 : 1,
                ),
                child: Row(
                  spacing: inset,
                  children: [
                    const Expanded(child: StadiumLegend()),
                    _separator(divide, 29),
                    controls,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _separator(Color color, double height) => SizedBox(
    width: 1,
    height: height,
    child: ColoredBox(color: color),
  );

  Widget _button(String label, IconData icon, VoidCallback action) =>
      IconButton(
        tooltip: label,
        onPressed: action,
        icon: Icon(icon, size: 19),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(44),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
}

class _MapToolbarFinish extends CustomPainter {
  const _MapToolbarFinish({
    required this.edge,
    required this.glint,
    required this.night,
    required this.radius,
  });

  final Color edge;
  final Color glint;
  final bool night;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = (Offset.zero & size).deflate(.5);
    final outline = radius.toRRect(bounds);
    final light = Offset(size.width * .48, bounds.top);
    final reflection = Paint()
      ..shader = ui.Gradient.radial(light, size.width * .46, [
        glint.withValues(alpha: night ? .18 : .09),
        glint.withValues(alpha: 0),
      ]);
    canvas.drawRRect(outline, reflection);
    canvas.drawRRect(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85
        ..color = edge,
    );
    canvas.drawRRect(
      outline,
      reflection
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.radial(light, size.width * .26, [
          glint.withValues(alpha: night ? .75 : .27),
          glint.withValues(alpha: 0),
        ]),
    );
  }

  @override
  bool shouldRepaint(covariant _MapToolbarFinish oldDelegate) =>
      oldDelegate.edge != edge ||
      oldDelegate.glint != glint ||
      oldDelegate.night != night ||
      oldDelegate.radius != radius;
}
