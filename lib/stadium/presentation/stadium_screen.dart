import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mock_stadium.dart';
import '../domain/stadium.dart';
import '../rendering/stadium_palette.dart';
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
  const StadiumScreen({super.key});

  @override
  State<StadiumScreen> createState() => _StadiumScreenState();
}

class _StadiumScreenState extends State<StadiumScreen> with RestorationMixin {
  final _canvas = GlobalKey<StadiumCanvasState>();
  final _savedBooking = RestorableString('');
  final _expanded = RestorableBool(false);
  final _activeStand = ValueNotifier<StadiumStand?>(null);
  late final _controller = StadiumController(createMockStadium());
  late final _camera = CameraController(_controller.stadium.bounds);

  @override
  String get restorationId => 'stadium-screen';

  void _saveBooking() {
    _savedBooking.value = _controller.restorationState;
    final stand = _activeStand.value;
    final filter = _controller.sectionFilter;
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
        icon: const Icon(
          Icons.check_circle_outline_rounded,
          color: StadiumPalette.accent,
        ),
        title: const Text('Đặt vé thành công'),
        content: Text(
          'Đã đặt ${receipt.count} vị trí · ${formatPrice(receipt.total)}\nĐây là giao dịch giả lập.',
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
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
    child: Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final safe = MediaQuery.paddingOf(context);
          final width = constraints.maxWidth - safe.horizontal;
          final height = constraints.maxHeight - safe.vertical;
          final wide = width >= 600 && width > height;
          final compact = wide || height < 620;
          final filters = StadiumFilters(
            controller: _controller,
            onPickSection: _pickSection,
            onFindSeats: _findSeats,
          );
          final map = _MapPanel(
            canvas: _canvas,
            controller: _controller,
            camera: _camera,
            activeStand: _activeStand,
            compact: wide,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrandHeader(compact: compact, inline: wide),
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
                                width: (width * .36).clamp(284, 330),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    filters,
                                    const StadiumLegend(),
                                    Expanded(
                                      child: LayoutBuilder(
                                        builder: (context, space) => Align(
                                          alignment: Alignment.bottomCenter,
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
                            const StadiumLegend(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                              child: _booking(
                                math.min(286, height * (compact ? .28 : .34)),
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
    super.dispose();
  }
}

class _MapPanel extends StatelessWidget {
  const _MapPanel({
    required this.canvas,
    required this.controller,
    required this.camera,
    required this.activeStand,
    required this.compact,
  });

  final GlobalKey<StadiumCanvasState> canvas;
  final StadiumController controller;
  final CameraController camera;
  final ValueNotifier<StadiumStand?> activeStand;
  final bool compact;

  @override
  Widget build(BuildContext context) => Material(
    color: StadiumPalette.map,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: StadiumPalette.border),
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MapHeading(
          controller: controller,
          activeStand: activeStand,
          compact: compact,
        ),
        const Divider(height: 1),
        Expanded(
          child: StadiumCanvas(
            key: canvas,
            camera: camera,
            controller: controller,
            activeStand: activeStand,
          ),
        ),
        const Divider(height: 1),
        ColoredBox(
          color: StadiumPalette.paper,
          child: Row(
            children: [
              Expanded(
                child: _SeatReadout(
                  controller: controller,
                  activeStand: activeStand,
                ),
              ),
              _MapControls(canvas: canvas),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MapHeading extends StatelessWidget {
  const _MapHeading({
    required this.controller,
    required this.activeStand,
    required this.compact,
  });

  final StadiumController controller;
  final ValueListenable<StadiumStand?> activeStand;
  final bool compact;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, activeStand]),
    builder: (context, _) {
      final stand = activeStand.value;
      final status = controller.statusFilter;
      final hasFilter = controller.hasFilter;
      final matches = hasFilter ? controller.matchingCount : null;
      final positionCount = stand == null
          ? controller.stadium.seats.length
          : controller.stadium.seats
                .where((seat) => seat.section.stand == stand)
                .length;
      final title = switch ((matches, status, stand)) {
        (0, _, _) => 'Không có vị trí phù hợp',
        (_, final status?, _) => status.label,
        (_, _, final stand?) => stand.label,
        _ => 'Trống Đồng',
      };
      final subtitle = title == 'Trống Đồng'
          ? 'Hà Nội · Sơ đồ mô phỏng'
          : 'Sân vận động Trống Đồng';
      return ColoredBox(
        color: StadiumPalette.paper,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, compact ? 4 : 8, 9, compact ? 4 : 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 14 : 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: StadiumPalette.muted,
                      ),
                    ),
                  ],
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
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 11,
                        color: StadiumPalette.muted,
                      ),
                      children: [
                        TextSpan(
                          text: '$positionCount',
                          style: const TextStyle(
                            color: StadiumPalette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const TextSpan(text: ' vị trí'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _SeatReadout extends StatelessWidget {
  const _SeatReadout({required this.controller, required this.activeStand});

  final StadiumController controller;
  final ValueListenable<StadiumStand?> activeStand;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, activeStand]),
    builder: (context, _) {
      final seat = controller.focused;
      if (seat == null) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            activeStand.value == null
                ? 'Chạm A–D để xem khán đài'
                : 'Chạm ghế để chọn',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: StadiumPalette.muted),
          ),
        );
      }
      final status = controller.statusOf(seat);
      return InkWell(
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
                      '${seat.id} · ${formatPrice(seat.price)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      status.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: StadiumPalette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: StadiumPalette.accent,
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MapControls extends StatelessWidget {
  const _MapControls({required this.canvas});
  final GlobalKey<StadiumCanvasState> canvas;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox(height: 22, child: VerticalDivider(width: 1)),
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

  Widget _button(String label, IconData icon, VoidCallback action) =>
      IconButton(
        tooltip: label,
        onPressed: action,
        icon: Icon(icon, size: 20),
        color: StadiumPalette.ink,
        style: IconButton.styleFrom(
          fixedSize: const Size(44, 44),
          padding: EdgeInsets.zero,
        ),
      );
}
