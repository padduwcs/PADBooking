import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/stadium_controller.dart';
import 'currency.dart';
import 'seat_view.dart';
import 'stadium_filters.dart';

void showSeatDetails(
  BuildContext context,
  StadiumController controller,
  Seat seat,
) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _SeatDetails(controller: controller, seat: seat),
  );
}

class _SeatDetails extends StatefulWidget {
  const _SeatDetails({required this.controller, required this.seat});

  final StadiumController controller;
  final Seat seat;

  @override
  State<_SeatDetails> createState() => _SeatDetailsState();
}

class _SeatDetailsState extends State<_SeatDetails> {
  bool _showPreview = false;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final seat = widget.seat;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final status = controller.statusOf(seat);
            final canToggle =
                status == SeatStatus.selected || status == SeatStatus.available;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        seat.id,
                        style: const TextStyle(
                          fontSize: 26,
                          letterSpacing: -.7,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      formatPrice(seat.price),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${seat.section.stand.label} · ${seat.section.tier.label}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: StadiumPalette.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${seat.section.type.label} · Hàng ${seat.row} · ${seat.positionLabel} ${seat.label}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: StadiumPalette.muted,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SeatStatusMark(status: status),
                    const SizedBox(width: 7),
                    Text(status.label, style: const TextStyle(fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 9),
                const Divider(),
                if (_showPreview) ...[
                  const Text(
                    'Góc nhìn mô phỏng',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  SeatView(seat: seat),
                  const SizedBox(height: 7),
                  Text(
                    '${seat.section.type.label} · ${seat.id}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: StadiumPalette.muted,
                    ),
                  ),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _showPreview = !_showPreview),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: Text(
                      _showPreview ? 'Thu gọn góc nhìn' : 'Xem góc nhìn',
                    ),
                  ),
                ),
                if (canToggle)
                  FilledButton(
                    onPressed: () => controller.activate(seat),
                    child: Text(
                      status == SeatStatus.selected
                          ? 'Bỏ chọn vị trí'
                          : 'Chọn vị trí',
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
