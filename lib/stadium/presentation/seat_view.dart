import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/seat_view_painter.dart';

class SeatView extends StatefulWidget {
  const SeatView({super.key, required this.seat});

  final Seat seat;

  @override
  State<SeatView> createState() => _SeatViewState();
}

class _SeatViewState extends State<SeatView> {
  final _yaw = ValueNotifier(0.0);
  late SeatViewPainter _painter;
  bool? _day;

  void _look(double delta) {
    final angle = _yaw.value + delta;
    _yaw.value = math.atan2(math.sin(angle), math.cos(angle));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final day = Theme.of(context).brightness == Brightness.light;
    if (_day == day) return;
    _day = day;
    _painter = SeatViewPainter(widget.seat, _yaw, day: day);
  }

  @override
  void didUpdateWidget(covariant SeatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seat != widget.seat) {
      _painter = SeatViewPainter(widget.seat, _yaw, day: _day!);
      _yaw.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: AspectRatio(
      aspectRatio: 1.61,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            image: true,
            label: 'Góc nhìn mô phỏng từ vị trí ${widget.seat.id}',
            child: GestureDetector(
              key: const Key('seat-panorama'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) =>
                  _look(-details.delta.dx * .0045),
              child: CustomPaint(painter: _painter),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Material(
                color: const Color(0xE817211C),
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _direction(
                      'Nhìn sang trái',
                      Icons.chevron_left_rounded,
                      () => _look(-.24),
                    ),
                    _direction(
                      'Nhìn về giữa sân',
                      Icons.center_focus_strong_outlined,
                      () => _yaw.value = 0,
                    ),
                    _direction(
                      'Nhìn sang phải',
                      Icons.chevron_right_rounded,
                      () => _look(.24),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _direction(String label, IconData icon, VoidCallback action) =>
      IconButton(
        tooltip: label,
        onPressed: action,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          foregroundColor: Colors.white,
          fixedSize: const Size(48, 40),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );

  @override
  void dispose() {
    _yaw.dispose();
    super.dispose();
  }
}
