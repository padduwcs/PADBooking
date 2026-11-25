import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/stadium_controller.dart';
import 'currency.dart';

class BookingSheet extends StatelessWidget {
  const BookingSheet({
    super.key,
    required this.controller,
    required this.expanded,
    required this.expandedHeight,
    required this.onExpanded,
    required this.onFocus,
    required this.onConfirm,
  });

  static const collapsedHeight = 62.0;
  static const _pinnedConfirmHeight = collapsedHeight + 90;
  static const _radius = BorderRadius.all(Radius.circular(10));
  static const toggleKey = Key('booking-toggle');
  static const confirmKey = Key('booking-confirm');

  final StadiumController controller;
  final bool expanded;
  final double expandedHeight;
  final ValueChanged<bool> onExpanded;
  final ValueChanged<Seat> onFocus;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 230),
      curve: Curves.easeInOutCubic,
      height: expanded
          ? math.max(collapsedHeight, expandedHeight)
          : collapsedHeight,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(1),
      decoration: const BoxDecoration(
        color: StadiumPalette.paper,
        borderRadius: _radius,
      ),
      foregroundDecoration: const BoxDecoration(
        border: Border.fromBorderSide(BorderSide(color: StadiumPalette.dark)),
        borderRadius: _radius,
      ),
      child: LayoutBuilder(
        builder: (context, space) {
          final showBody = space.maxHeight > collapsedHeight;
          final pinFooter = space.maxHeight >= _pinnedConfirmHeight;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BookingSummary(
                total: controller.total,
                count: controller.selectedCount,
                expanded: expanded,
                onExpanded: onExpanded,
              ),
              if (showBody)
                Expanded(
                  child: Material(
                    color: StadiumPalette.paper,
                    child: Column(
                      children: [
                        Expanded(
                          child: _BookingItems(
                            controller: controller,
                            onFocus: onFocus,
                            footer: pinFooter ? null : _confirmButton(),
                          ),
                        ),
                        if (pinFooter) ...[
                          const Divider(height: 1),
                          _confirmButton(),
                        ],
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

  Widget _confirmButton() => Padding(
    padding: const EdgeInsets.fromLTRB(10, 5, 10, 6),
    child: SizedBox(
      width: double.infinity,
      child: FilledButton(
        key: confirmKey,
        onPressed: controller.selectedCount == 0 ? null : onConfirm,
        style: FilledButton.styleFrom(
          backgroundColor: StadiumPalette.gold,
          foregroundColor: StadiumPalette.dark,
        ),
        child: const Text('Xác nhận đặt vé'),
      ),
    ),
  );
}

class _BookingSummary extends StatelessWidget {
  const _BookingSummary({
    required this.total,
    required this.count,
    required this.expanded,
    required this.onExpanded,
  });

  final int total;
  final int count;
  final bool expanded;
  final ValueChanged<bool> onExpanded;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: BookingSheet.collapsedHeight - 2,
    child: Material(
      color: StadiumPalette.dark,
      child: GestureDetector(
        onVerticalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity.abs() >= 45) onExpanded(velocity < 0);
        },
        child: InkWell(
          key: BookingSheet.toggleKey,
          onTap: () => onExpanded(!expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Row(
              children: [
                const Icon(
                  Icons.confirmation_number_outlined,
                  color: StadiumPalette.onDark,
                  size: 22,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        expanded ? 'Chi tiết đặt vé' : 'Vé của bạn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: StadiumPalette.gold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$count vị trí đã chọn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: StadiumPalette.mutedOnDark,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatPrice(total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: StadiumPalette.gold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_up,
                  size: 21,
                  color: StadiumPalette.onDark,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _BookingItems extends StatelessWidget {
  const _BookingItems({
    required this.controller,
    required this.onFocus,
    this.footer,
  });

  final StadiumController controller;
  final ValueChanged<Seat> onFocus;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final selected = controller.selected.toList(growable: false);
    if (selected.isEmpty) {
      return ListView(
        padding: EdgeInsets.zero,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Text(
              'Chưa có vị trí nào. Chạm vào một vị trí trống trên sơ đồ để chọn vé.',
              style: TextStyle(fontSize: 12, color: StadiumPalette.muted),
            ),
          ),
          ?footer,
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      itemCount: selected.length + (footer == null ? 0 : 1),
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == selected.length) return footer!;
        final seat = selected[index];
        return ListTile(
          key: ValueKey('booking-${seat.id}'),
          visualDensity: VisualDensity.compact,
          contentPadding: const EdgeInsets.only(left: 8),
          onTap: () => onFocus(seat),
          title: Text(
            seat.id,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${seat.section.stand.code} · ${seat.section.tier.label} · Hàng ${seat.row}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: StadiumPalette.muted),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatPrice(seat.price),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                key: ValueKey('remove-${seat.id}'),
                tooltip: 'Xóa ${seat.id}',
                onPressed: () => controller.remove(seat),
                icon: const Icon(Icons.close, size: 17),
              ),
            ],
          ),
        );
      },
    );
  }
}
