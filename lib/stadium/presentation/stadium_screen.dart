import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mock_stadium.dart';
import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';
import 'booking_sheet.dart';
import 'brand_header.dart';
import 'currency.dart';
import 'seat_details.dart';
import 'stadium_canvas.dart';
import 'stadium_filters.dart';
import 'stadium_quick_actions.dart';

class StadiumScreen extends StatefulWidget {
  const StadiumScreen({super.key, required this.onToggleAppearance});

  final VoidCallback onToggleAppearance;

  @override
  State<StadiumScreen> createState() => _StadiumScreenState();
}

class _StadiumScreenState extends State<StadiumScreen> with RestorationMixin {
  final _canvas = GlobalKey<StadiumCanvasState>();
  final _savedBooking = RestorableString('');
  final _expanded = RestorableBool(false);
  final _activeStand = ValueNotifier<StadiumStand?>(null);
  final _activeSection = ValueNotifier<StadiumSection?>(null);
  late final _controller = StadiumController(createMockStadium());
  late final _camera = CameraController(
    _controller.stadium.bounds,
    footprint: StadiumGeometry.cameraFootprint,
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final safe = MediaQuery.paddingOf(context);
          final width = constraints.maxWidth - safe.horizontal;
          final height = constraints.maxHeight - safe.vertical;
          final wide = width > height;
          final compact = wide || height < 620;
          final inlineSeatActions =
              !wide &&
              compact &&
              MediaQuery.textScalerOf(context).scale(13) >= 18;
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
            compact: compact,
            inlineSeatActions: inlineSeatActions,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrandHeader(compact: compact),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: wide
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: map),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: math.min(340, width * .41),
                                child: LayoutBuilder(
                                  builder: (context, space) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: SingleChildScrollView(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              filters,
                                              _SeatReadout(
                                                controller: _controller,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      _booking(
                                        math.max(0, space.maxHeight - 60),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            filters,
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  2,
                                  12,
                                  0,
                                ),
                                child: map,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (!inlineSeatActions)
                                    _SeatReadout(controller: _controller),
                                  _booking(
                                    math.min(
                                      336,
                                      height * (compact ? .30 : .39),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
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
    required this.compact,
    required this.inlineSeatActions,
  });

  final GlobalKey<StadiumCanvasState> canvas;
  final StadiumController controller;
  final CameraController camera;
  final ValueNotifier<StadiumStand?> activeStand;
  final ValueNotifier<StadiumSection?> activeSection;
  final bool compact;
  final bool inlineSeatActions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MapHeading(
          controller: controller,
          activeStand: activeStand,
          activeSection: activeSection,
          compact: compact,
        ),
        Expanded(
          child: Material(
            color: colors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: colors.outlineVariant),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),
            child: StadiumCanvas(
              key: canvas,
              camera: camera,
              controller: controller,
              activeStand: activeStand,
              activeSection: activeSection,
            ),
          ),
        ),
        const StadiumLegend(),
        _MapControls(
          canvas: canvas,
          inlineController: inlineSeatActions ? controller : null,
        ),
      ],
    );
  }
}

class _MapHeading extends StatelessWidget {
  const _MapHeading({
    required this.controller,
    required this.activeStand,
    required this.activeSection,
    required this.compact,
  });

  final StadiumController controller;
  final ValueListenable<StadiumStand?> activeStand;
  final ValueListenable<StadiumSection?> activeSection;
  final bool compact;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, activeStand, activeSection]),
    builder: (context, _) {
      final colors = Theme.of(context).colorScheme;
      final stand = activeStand.value;
      final section = activeSection.value;
      final status = controller.statusFilter;
      final hasFilter = controller.hasFilter;
      final focused = controller.focused;
      final outside = focused != null && !controller.matches(focused);
      final matches = controller.matchingCount;
      final location = stand?.label ?? 'Sân vận động Trống Đồng';
      final title = outside
          ? 'Vị trí ngoài bộ lọc'
          : matches == 0
          ? 'Không có vị trí phù hợp'
          : location;
      final isVenue = title == location && stand == null;
      final criteria = [
        if (controller.sectionFilter case final type?) type.label,
        if (status != null) status.label,
      ];
      final subtitle = hasFilter
          ? '${outside ? '${focused.id} · ' : ''}$matches kết quả · ${criteria.join(' · ')}'
          : section != null
          ? '${section.tier.label} · ${section.type.label} · ${section.id}'
          : stand != null
          ? 'Hai tầng'
          : null;
      final media = MediaQuery.of(context);
      final fitTitle =
          (media.orientation == Orientation.landscape &&
              media.size.height < 370) ||
          (compact && media.textScaler.scale(13) >= 18);
      final heading = Text(
        title,
        textAlign: TextAlign.center,
        maxLines: fitTitle ? 1 : 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: isVenue ? 'Lora' : null,
          fontVariations: isVenue ? const [FontVariation.weight(600)] : null,
          fontSize: isVenue ? (compact ? 17 : 23) : (compact ? 15 : 18),
          color: colors.onSurface,
          height: 1.2,
          letterSpacing: -.3,
          fontWeight: isVenue ? FontWeight.w400 : FontWeight.w700,
        ),
      );
      return Padding(
        padding: EdgeInsets.fromLTRB(8, compact ? 3 : 7, 8, compact ? 6 : 12),
        child: Column(
          children: [
            if (fitTitle)
              FittedBox(fit: BoxFit.scaleDown, child: heading)
            else
              heading,
            if (subtitle != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.only(top: hasFilter ? 0 : 3),
                      child: Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.16,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  if (hasFilter)
                    TextButton(
                      onPressed: controller.clearFilters,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(44, 34),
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
          ],
        ),
      );
    },
  );
}

class _SeatReadout extends StatelessWidget {
  const _SeatReadout({required this.controller});

  final StadiumController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final colors = Theme.of(context).colorScheme;
      final seat = controller.focused;
      final largeText = MediaQuery.textScalerOf(context).scale(13) >= 18;
      if (seat == null) return const SizedBox.shrink();
      final status = controller.statusOf(seat);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const Key('seat-details'),
                  onTap: () => showSeatDetails(context, controller, seat),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(11, 5, 2, 5),
                    child: Row(
                      children: [
                        SeatStatusMark(status: status),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                largeText
                                    ? seat.id
                                    : '${seat.id} · ${formatPrice(seat.price)}',
                                semanticsLabel: largeText
                                    ? '${seat.id} · ${formatPrice(seat.price)} · ${status.label}'
                                    : null,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurface,
                                ),
                              ),
                              if (!largeText)
                                Text(
                                  status.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: colors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Xem góc nhìn từ ghế',
                onPressed: () =>
                    showSeatDetails(context, controller, seat, preview: true),
                icon: Icon(
                  Icons.visibility_outlined,
                  size: 19,
                  color: colors.primary,
                ),
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  fixedSize: const Size(48, 44),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MapControls extends StatelessWidget {
  const _MapControls({required this.canvas, this.inlineController});
  final GlobalKey<StadiumCanvasState> canvas;
  final StadiumController? inlineController;

  @override
  Widget build(BuildContext context) {
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        _button(
          'Thu nhỏ',
          Icons.remove_rounded,
          () => canvas.currentState?.zoom(1 / 1.45),
        ),
        _button(
          'Phóng to',
          Icons.add_rounded,
          () => canvas.currentState?.zoom(1.45),
        ),
        _button(
          'Đặt lại góc nhìn',
          Icons.fit_screen_outlined,
          () => canvas.currentState?.reset(),
        ),
      ],
    );
    final controller = inlineController;
    if (controller == null) return Center(child: controls);
    return ListenableBuilder(
      listenable: controller,
      child: controls,
      builder: (context, controls) {
        final seat = controller.focused;
        return Stack(
          alignment: Alignment.center,
          children: [
            controls!,
            if (seat != null) ...[
              PositionedDirectional(
                start: 0,
                child: _button(
                  'Chi tiết ${seat.id}',
                  Icons.info_outline_rounded,
                  () => showSeatDetails(context, controller, seat),
                ),
              ),
              PositionedDirectional(
                end: 0,
                child: _button(
                  'Xem góc nhìn từ ghế',
                  Icons.visibility_outlined,
                  () =>
                      showSeatDetails(context, controller, seat, preview: true),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _button(String label, IconData icon, VoidCallback action) =>
      IconButton(
        tooltip: label,
        onPressed: action,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          fixedSize: const Size(46, 44),
          padding: EdgeInsets.zero,
        ),
      );
}
