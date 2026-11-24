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

  static const collapsedHeight = 76.0;
  static const _pinnedConfirmHeight = collapsedHeight + 80;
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
      duration: const Duration(milliseconds: 230),
      curve: Curves.easeInOutCubic,
      height: expanded
          ? math.max(collapsedHeight, expandedHeight)
          : collapsedHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: StadiumPalette.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x091B4476),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          children: [
            GestureDetector(
              onVerticalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity.abs() >= 45) onExpanded(velocity < 0);
              },
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: toggleKey,
                  onTap: () => onExpanded(!expanded),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 7, 12, 10),
                    child: Column(
                      children: [
                        Container(
                          width: 31,
                          height: 3,
                          decoration: BoxDecoration(
                            color: const Color(0xFFBCCAF1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF647DF0),
                                    StadiumPalette.blue,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.confirmation_number_outlined,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    expanded ? 'Chi tiết đặt vé' : 'Vé của bạn',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    child: Text(
                                      '${controller.selectedCount} vị trí đã chọn',
                                      key: ValueKey(controller.selectedCount),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: StadiumPalette.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Flexible(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      formatPrice(controller.total),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: StadiumPalette.blue,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      expanded ? 'Thu gọn' : 'Xem vé',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: StadiumPalette.muted,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Icon(
                              expanded
                                  ? Icons.keyboard_arrow_down_rounded
                                  : Icons.keyboard_arrow_up_rounded,
                              size: 22,
                              color: StadiumPalette.muted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (constraints.maxHeight >= collapsedHeight + 10)
              Expanded(
                child: Column(
                  children: [
                    const Divider(height: 1, color: StadiumPalette.border),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: _BookingItems(
                          controller: controller,
                          onFocus: onFocus,
                          footer: constraints.maxHeight < _pinnedConfirmHeight
                              ? _confirmButton()
                              : null,
                        ),
                      ),
                    ),
                    if (constraints.maxHeight >= _pinnedConfirmHeight)
                      _confirmButton(),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _confirmButton() => Padding(
    padding: const EdgeInsets.fromLTRB(12, 5, 12, 8),
    child: SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        key: confirmKey,
        onPressed: controller.selectedCount == 0 ? null : onConfirm,
        icon: const Icon(Icons.check_rounded, size: 19),
        label: const Text('Xác nhận đặt vé'),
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
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              'Chưa có vị trí nào. Chạm vào một vị trí trống trên sơ đồ để chọn vé.',
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                color: StadiumPalette.muted,
              ),
            ),
          ),
          ?footer,
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      itemCount: selected.length + (footer == null ? 0 : 1),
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
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            '${seat.section.type.label} · Hàng ${seat.row} · ${seat.positionLabel} ${seat.label}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: StadiumPalette.muted),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatPrice(seat.price),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                key: ValueKey('remove-${seat.id}'),
                tooltip: 'Xóa ${seat.id}',
                onPressed: () => controller.remove(seat),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 19,
                  color: StadiumPalette.muted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
