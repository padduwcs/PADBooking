import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../state/stadium_controller.dart';
import 'currency.dart';
import 'seat_view.dart';
import 'stadium_filters.dart';

void showSeatDetails(
  BuildContext context,
  StadiumController controller,
  Seat seat, {
  bool preview = false,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (context) =>
        _SeatDetails(controller: controller, seat: seat, preview: preview),
  );
}

class _SeatDetails extends StatefulWidget {
  const _SeatDetails({
    required this.controller,
    required this.seat,
    required this.preview,
  });

  final StadiumController controller;
  final Seat seat;
  final bool preview;

  @override
  State<_SeatDetails> createState() => _SeatDetailsState();
}

class _SeatDetailsState extends State<_SeatDetails> {
  late bool _showPreview = widget.preview;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final seat = widget.seat;
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final status = controller.statusOf(seat);
            final canToggle =
                status == SeatStatus.selected || status == SeatStatus.available;
            final price = Text(
              formatPrice(seat.price),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            );
            final statusLabel = Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                SeatStatusMark(status: status),
                Flexible(child: Text(status.label, style: secondary)),
              ],
            );
            final select = canToggle
                ? FilledButton(
                    onPressed: () => controller.activate(seat),
                    child: Text(
                      status == SeatStatus.selected
                          ? 'Bỏ chọn vị trí'
                          : 'Chọn vị trí',
                    ),
                  )
                : null;

            if (_showPreview) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (!widget.preview)
                        IconButton(
                          tooltip: 'Quay lại chi tiết ghế',
                          onPressed: () => setState(() => _showPreview = false),
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Góc nhìn từ ghế',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(seat.id, style: secondary),
                          ],
                        ),
                      ),
                      if (widget.preview)
                        IconButton(
                          tooltip: 'Đóng góc nhìn',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SeatView(seat: seat),
                  const SizedBox(height: 12),
                  OverflowBar(
                    alignment: MainAxisAlignment.spaceBetween,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 12,
                    overflowSpacing: 8,
                    children: [price, select ?? statusLabel],
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      seat.id,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    price,
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${seat.section.stand.label} · ${seat.section.tier.label}',
                  style: secondary,
                ),
                const SizedBox(height: 3),
                Text(
                  '${seat.section.type.label} · Hàng ${seat.row} · ${seat.positionLabel} ${seat.label}',
                  style: secondary,
                ),
                const SizedBox(height: 10),
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.start,
                  spacing: 8,
                  children: [
                    statusLabel,
                    TextButton.icon(
                      onPressed: () => setState(() => _showPreview = true),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('Xem góc nhìn'),
                    ),
                  ],
                ),
                ?select,
              ],
            );
          },
        ),
      ),
    );
  }
}
