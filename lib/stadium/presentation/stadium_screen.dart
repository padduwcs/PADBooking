import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/mock_stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/camera_controller.dart';
import '../state/stadium_controller.dart';
import 'booking_sheet.dart';
import 'currency.dart';
import 'seat_details.dart';
import 'stadium_canvas.dart';
import 'stadium_filters.dart';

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 52,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const Border(bottom: BorderSide(color: StadiumPalette.border)),
      titleSpacing: 16,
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
          );
          final sheet = BookingSheet(
            controller: _controller,
            expanded: _expanded.value,
            expandedHeight: wide
                ? constraints.maxHeight - (compact ? 111 : 144)
                : math.min(335, constraints.maxHeight * (compact ? .33 : .42)),
            onExpanded: (value) => setState(() => _expanded.value = value),
            onFocus: (seat) => _canvas.currentState?.focusSeat(seat),
            onConfirm: _confirm,
          );
          final filters = StadiumFilters(controller: _controller);
          final title = _StadiumTitle(compact: compact);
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

class _StadiumTitle extends StatelessWidget {
  const _StadiumTitle({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sân vận động Aurora',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: compact ? 22 : 27,
            letterSpacing: -.65,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (!compact)
          const Text(
            'Chạm vào khán đài để phóng to hoặc chọn vị trí trên sơ đồ.',
            maxLines: 2,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: StadiumPalette.muted,
            ),
          ),
      ],
    ),
  );
}

class _MapPanel extends StatelessWidget {
  const _MapPanel({
    required this.canvas,
    required this.controller,
    required this.camera,
    required this.compact,
  });

  final GlobalKey<StadiumCanvasState> canvas;
  final StadiumController controller;
  final CameraController camera;
  final bool compact;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(23),
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: StadiumPalette.border),
        borderRadius: BorderRadius.circular(23),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF5F9FF), StadiumPalette.map, Color(0xFFE8F0FB)],
        ),
      ),
      child: Column(
        children: [
          const StadiumLegend(),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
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
                      if (seat == null) return const SizedBox.shrink();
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
                            seat.id,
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
