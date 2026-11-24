import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/stadium_controller.dart';
import 'currency.dart';
import 'seat_view.dart';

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
    backgroundColor: Colors.white,
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final status = controller.statusOf(seat);
            final canToggle =
                status == SeatStatus.selected || status == SeatStatus.available;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  seat.id,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                Text(
                  '${seat.section.type.label} · Khu ${seat.section.id} · Hàng ${seat.row} · ${seat.positionLabel} ${seat.label}',
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 12,
                      color: StadiumPalette.status(status),
                    ),
                    const SizedBox(width: 7),
                    Expanded(child: Text(status.label)),
                    Text(
                      formatPrice(seat.price),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: StadiumPalette.blue,
                      ),
                    ),
                  ],
                ),
                if (canToggle) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => controller.activate(seat),
                      child: Text(
                        status == SeatStatus.selected
                            ? 'Bỏ chọn vị trí'
                            : 'Chọn vị trí',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => showSeatView(context, seat),
                    icon: const Icon(Icons.visibility_outlined, size: 19),
                    label: const Text('Xem góc nhìn'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
