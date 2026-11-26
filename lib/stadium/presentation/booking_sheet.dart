import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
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

  static const _radius = BorderRadius.all(Radius.circular(15));
  static const toggleKey = Key('booking-toggle');
  static const confirmKey = Key('booking-confirm');
  static const listKey = PageStorageKey<String>('booking-list');

  final StadiumController controller;
  final bool expanded;
  final double expandedHeight;
  final ValueChanged<bool> onExpanded;
  final ValueChanged<Seat> onFocus;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final text = MediaQuery.textScalerOf(context);
      final stacked = constraints.maxWidth < text.scale(215);
      final headerHeight = math.max(
        64.0,
        19 +
            (text.scale(13) + text.scale(11) + (stacked ? text.scale(15) : 0)) *
                1.4,
      );
      final footerHeight = math.max(46.0, text.scale(13) * 1.4 + 19) + 11;
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final count = controller.selectedCount;
          final rowHeight = math.max(
            55.0,
            16 +
                (text.scale(13) +
                        text.scale(11) +
                        (stacked ? text.scale(10) : 0)) *
                    1.45,
          );
          final listHeight = count == 0
              ? math.max(52.0, text.scale(12) * 3 + 18)
              : rowHeight * count;
          final openHeight = math.min(
            expandedHeight,
            headerHeight + footerHeight + listHeight + 4,
          );
          return AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 230),
            curve: Curves.easeInOutCubic,
            height: expanded
                ? math.max(headerHeight + 2, openHeight)
                : headerHeight + 2,
            clipBehavior: Clip.antiAlias,
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: _radius,
            ),
            foregroundDecoration: BoxDecoration(
              border: Border.fromBorderSide(
                BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              borderRadius: _radius,
            ),
            child: LayoutBuilder(
              builder: (context, space) {
                final showBody = space.maxHeight > headerHeight + 1;
                final pinFooter =
                    space.maxHeight >= headerHeight + footerHeight + 44;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _BookingSummary(
                      height: headerHeight,
                      stacked: stacked,
                      total: controller.total,
                      count: count,
                      expanded: expanded,
                      onExpanded: onExpanded,
                    ),
                    if (showBody) const Divider(height: 1),
                    if (showBody)
                      Expanded(
                        child: Material(
                          color: Theme.of(context).colorScheme.surface,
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
          );
        },
      );
    },
  );

  Widget _confirmButton() => Padding(
    padding: const EdgeInsets.fromLTRB(10, 5, 10, 6),
    child: SizedBox(
      width: double.infinity,
      child: FilledButton(
        key: confirmKey,
        onPressed: controller.selectedCount == 0 ? null : onConfirm,
        child: const Text('Xác nhận đặt vé', textAlign: TextAlign.center),
      ),
    ),
  );
}

class _BookingSummary extends StatelessWidget {
  const _BookingSummary({
    required this.height,
    required this.stacked,
    required this.total,
    required this.count,
    required this.expanded,
    required this.onExpanded,
  });

  final int total;
  final int count;
  final bool expanded;
  final ValueChanged<bool> onExpanded;
  final double height;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final price = Text(
      formatPrice(total),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 15,
        color: colors.primary,
        fontWeight: FontWeight.w700,
      ),
    );
    return SizedBox(
      height: height,
      child: Material(
        color: colors.surface,
        child: InkWell(
          key: BookingSheet.toggleKey,
          onTap: () => onExpanded(!expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  color: colors.primary,
                  size: 21,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Vé của bạn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$count vị trí đã chọn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      if (stacked && count > 0) price,
                    ],
                  ),
                ),
                if (!stacked && count > 0) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: price,
                    ),
                  ),
                ],
                const SizedBox(width: 5),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_up,
                  size: 21,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingItems extends StatefulWidget {
  const _BookingItems({
    required this.controller,
    required this.onFocus,
    this.footer,
  });

  final StadiumController controller;
  final ValueChanged<Seat> onFocus;
  final Widget? footer;

  @override
  State<_BookingItems> createState() => _BookingItemsState();
}

class _BookingItemsState extends State<_BookingItems> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.controller.selected.toList(growable: false);
    final rowCount = math.max(1, selected.length);
    final footer = widget.footer;
    return Scrollbar(
      controller: _scroll,
      thumbVisibility: true,
      interactive: true,
      thickness: 4,
      radius: const Radius.circular(8),
      child: ListView.separated(
        key: BookingSheet.listKey,
        controller: _scroll,
        primary: false,
        padding: const EdgeInsets.only(left: 4, right: 9),
        itemCount: rowCount + (footer == null ? 0 : 1),
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == rowCount) return footer!;
          if (selected.isEmpty) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 8, 8),
              child: Text(
                'Chưa có vị trí nào. Chọn ghế trên sơ đồ.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          final seat = selected[index];
          return Row(
            key: ValueKey('booking-${seat.id}'),
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => widget.onFocus(seat),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(9, 7, 3, 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          seat.id,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          children: [
                            Text(
                              '${seat.section.stand.code} · ${seat.section.tier.label} · Hàng ${seat.row}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                            Text(
                              formatPrice(seat.price),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Định vị ${seat.id}',
                onPressed: () => widget.onFocus(seat),
                icon: Icon(
                  Icons.my_location_rounded,
                  size: 17,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              IconButton(
                key: ValueKey('remove-${seat.id}'),
                tooltip: 'Xóa ${seat.id}',
                onPressed: () => widget.controller.remove(seat),
                icon: const Icon(Icons.close, size: 17),
              ),
            ],
          );
        },
      ),
    );
  }
}
