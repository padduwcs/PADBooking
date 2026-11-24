import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mock_stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';
import 'aurora_header.dart';
import 'booking_sheet.dart';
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
  late final _controller = StadiumController(createMockStadium());
  late final _camera = CameraController(_controller.stadium.bounds);

  @override
  String get restorationId => 'stadium-screen';

  void _saveBooking() {
    _savedBooking.value = _controller.restorationState;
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
          color: StadiumPalette.blue,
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 52,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const Border(bottom: BorderSide(color: StadiumPalette.border)),
      titleSpacing: 16,
      actions: [
        TextButton.icon(
          key: const Key('pick-section'),
          onPressed: _pickSection,
          icon: const Icon(Icons.grid_view_rounded, size: 16),
          label: const Text('Khán đài'),
          style: TextButton.styleFrom(
            foregroundColor: StadiumPalette.blue,
            visualDensity: VisualDensity.compact,
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 9),
      ],
      title: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: StadiumPalette.blue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Padding(
              padding: EdgeInsets.all(7),
              child: Icon(
                Icons.stadium_outlined,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
          const SizedBox(width: 9),
          const Flexible(
            child: Text(
              'Stadium Booking',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    ),
    body: SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide =
              constraints.maxWidth >= 600 &&
              constraints.maxWidth > constraints.maxHeight;
          final compact = constraints.maxHeight < (wide ? 360 : 555);
          final map = _MapPanel(
            canvas: _canvas,
            controller: _controller,
            camera: _camera,
            compact: compact,
            onFindSeats: _findSeats,
          );
          final sheet = BookingSheet(
            controller: _controller,
            expanded: _expanded.value,
            expandedHeight: wide
                ? constraints.maxHeight - (compact ? 133 : 142)
                : math.min(305, constraints.maxHeight * (compact ? .28 : .37)),
            onExpanded: (value) => setState(() => _expanded.value = value),
            onFocus: (seat) => _canvas.currentState?.focusSeat(seat),
            onConfirm: _confirm,
          );
          final filters = StadiumFilters(
            controller: _controller,
            showZoneMarks: !wide && constraints.maxWidth >= 355,
          );
          final title = AuroraHeader(
            compact: compact || _expanded.value,
            sections: _controller.stadium.sections.length,
            positions: _controller.stadium.seats.length,
          );
          return Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              compact ? 7 : 14,
              14,
              compact ? 6 : 10,
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: map),
                      const SizedBox(width: 13),
                      SizedBox(
                        width: (constraints.maxWidth * .39).clamp(270.0, 342.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            title,
                            const SizedBox(height: 4),
                            filters,
                            const Spacer(),
                            sheet,
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      title,
                      SizedBox(height: compact ? 3 : 8),
                      filters,
                      SizedBox(height: compact ? 3 : 7),
                      Expanded(child: map),
                      SizedBox(height: compact ? 6 : 11),
                      sheet,
                    ],
                  ),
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
    super.dispose();
  }
}

class _MapPanel extends StatelessWidget {
  const _MapPanel({
    required this.canvas,
    required this.controller,
    required this.camera,
    required this.compact,
    required this.onFindSeats,
  });

  final GlobalKey<StadiumCanvasState> canvas;
  final StadiumController controller;
  final CameraController camera;
  final bool compact;
  final VoidCallback onFindSeats;

  Widget _findButton() => TextButton.icon(
    key: const Key('find-adjacent'),
    onPressed: onFindSeats,
    icon: const Icon(Icons.auto_awesome_rounded, size: 16),
    label: const Text('Tìm ghế', maxLines: 1, overflow: TextOverflow.ellipsis),
    style: TextButton.styleFrom(
      foregroundColor: StadiumPalette.blue,
      backgroundColor: const Color(0xFFE9EFFF),
      visualDensity: VisualDensity.compact,
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
    ),
  );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(23),
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: StadiumPalette.border),
        borderRadius: BorderRadius.circular(23),
        color: const Color(0xFFF6F9FF),
      ),
      child: Column(
        children: [
          if (!compact)
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 4, 9, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sơ đồ chỗ ngồi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        letterSpacing: -.3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _findButton(),
                ],
              ),
            ),
          const StadiumLegend(),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                const StadiumMapBackdrop(),
                StadiumCanvas(
                  key: canvas,
                  camera: camera,
                  controller: controller,
                ),
                Positioned(
                  top: 4,
                  left: 10,
                  right: 10,
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      final status = controller.statusFilter;
                      final noResults =
                          controller.hasFilter && controller.matchingCount == 0;
                      if (status == null && !noResults) {
                        return const SizedBox.shrink();
                      }
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10, right: 3),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.filter_alt_outlined,
                                  size: 16,
                                  color: StadiumPalette.blue,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    noResults
                                        ? 'Không có vị trí phù hợp'
                                        : status!.label,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: controller.clearFilters,
                                  child: const Text('Xóa lọc'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(9, 0, 9, compact ? 4 : 8),
            child: Row(
              children: [
                Expanded(
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      final seat = controller.focused;
                      if (seat == null) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: compact
                              ? _findButton()
                              : const Text(
                                  'Kéo để khám phá sơ đồ',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: StadiumPalette.muted,
                                  ),
                                ),
                        );
                      }
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          key: const Key('seat-details'),
                          onPressed: () =>
                              showSeatDetails(context, controller, seat),
                          icon: Icon(
                            Icons.circle,
                            size: 11,
                            color: StadiumPalette.status(
                              controller.statusOf(seat),
                            ),
                          ),
                          label: Text(
                            compact
                                ? seat.id
                                : '${seat.id} · ${formatPrice(seat.price)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: StadiumPalette.ink,
                            backgroundColor: Colors.white,
                            visualDensity: VisualDensity.compact,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (compact)
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => controller.focused == null
                        ? const SizedBox.shrink()
                        : IconButton(
                            key: const Key('find-adjacent'),
                            tooltip: 'Tìm ghế',
                            onPressed: onFindSeats,
                            icon: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 18,
                            ),
                            color: StadiumPalette.blue,
                            visualDensity: VisualDensity.compact,
                          ),
                  ),
                _MapControls(canvas: canvas),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _MapControls extends StatelessWidget {
  const _MapControls({required this.canvas});
  final GlobalKey<StadiumCanvasState> canvas;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 1,
    shadowColor: const Color(0x22274670),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(13),
      side: const BorderSide(color: StadiumPalette.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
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
        const SizedBox(
          height: 21,
          child: VerticalDivider(width: 1, color: StadiumPalette.border),
        ),
        _button(
          'Đặt lại góc nhìn',
          Icons.center_focus_strong_rounded,
          () => canvas.currentState?.reset(),
        ),
      ],
    ),
  );

  Widget _button(String label, IconData icon, VoidCallback action) =>
      IconButton(
        tooltip: label,
        onPressed: action,
        icon: Icon(icon, size: 19),
        color: StadiumPalette.ink,
        style: IconButton.styleFrom(
          minimumSize: const Size(42, 41),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
}
