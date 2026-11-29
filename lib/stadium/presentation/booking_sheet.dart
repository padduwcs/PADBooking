import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../state/stadium_controller.dart';
import 'currency.dart';
import 'seat_details.dart';
import 'stadium_filters.dart';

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

  static const toggleKey = Key('booking-toggle');
  static const confirmKey = Key('booking-confirm');
  static const listKey = PageStorageKey<String>('booking-list');
  static const _inlineSeatWidth = 137.0;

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
      final stackedList = constraints.maxWidth < text.scale(215);
      final colors = Theme.of(context).colorScheme;
      final footerHeight = math.max(46.0, text.scale(13) * 1.4 + 19) + 11;
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final count = controller.selectedCount;
          final focused = controller.focused;
          final inlineSeat =
              focused != null &&
              constraints.maxWidth >= 354 &&
              text.scale(12) <= 12;
          final selection = '$count vị trí đã chọn';
          final total = count > 0 ? formatPrice(controller.total) : null;
          final stackTotal =
              total != null &&
              _BookingSummary.needsStackedTotal(
                context,
                constraints.maxWidth - (inlineSeat ? _inlineSeatWidth : 0),
                inlineSeat,
                selection,
                total,
              );
          final headerHeight = _BookingSummary.preferredHeight(
            text,
            inlineSeat,
            stackTotal,
          );
          final seatHeight = focused == null || inlineSeat
              ? 0.0
              : math.max(44.0, 10 + (text.scale(12) + text.scale(10)) * 1.2);
          final rowHeight = math.max(
            55.0,
            16 +
                (text.scale(13) +
                        text.scale(11) +
                        (stackedList ? text.scale(10) : 0)) *
                    1.45,
          );
          final listHeight = count == 0
              ? math.max(52.0, text.scale(12) * 3 + 18)
              : rowHeight * count;
          final bodyHeight = math.min(
            math.max(0.0, expandedHeight - seatHeight - headerHeight),
            footerHeight + listHeight + 1,
          );
          final summary = _BookingSummary(
            height: headerHeight,
            stackTotal: stackTotal,
            compact: inlineSeat,
            total: total,
            selection: selection,
            expanded: expanded,
            onExpanded: onExpanded,
          );
          return Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: colors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                      colors.surface,
                      colors.surfaceContainerHighest,
                      .74,
                    )!,
                    colors.surface,
                  ],
                ),
              ),
              child: CustomPaint(
                painter: _TicketRim(
                  day: colors.brightness == Brightness.light,
                  outline: colors.primary,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (inlineSeat)
                      Row(
                        children: [
                          SizedBox(
                            width: _inlineSeatWidth,
                            child: _BookingSeatActions(
                              controller: controller,
                              seat: focused,
                              height: headerHeight,
                              compact: true,
                            ),
                          ),
                          Expanded(child: summary),
                        ],
                      )
                    else ...[
                      if (focused != null)
                        _BookingSeatActions(
                          controller: controller,
                          seat: focused,
                          height: seatHeight,
                        ),
                      summary,
                    ],
                    AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 230),
                      curve: Curves.easeInOutCubic,
                      height: expanded ? bodyHeight : 0,
                      child: LayoutBuilder(
                        builder: (context, space) {
                          if (space.maxHeight <= 1) {
                            return const SizedBox.shrink();
                          }
                          final pinFooter =
                              space.maxHeight >= footerHeight + 45;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Divider(height: 1),
                              Expanded(
                                child: _BookingItems(
                                  controller: controller,
                                  onFocus: onFocus,
                                  footer: pinFooter ? null : _confirmButton(),
                                ),
                              ),
                              if (pinFooter) _confirmButton(),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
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

class _TicketRim extends CustomPainter {
  const _TicketRim({required this.day, required this.outline});

  final bool day;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(.9);
    final rim = RRect.fromRectAndRadius(bounds, const Radius.circular(17));
    const gold = Color(0xFFFFD087);
    if (!day) {
      canvas.save();
      canvas.clipRRect(rim);
      for (final (center, strength) in [
        (bounds.topCenter, .33),
        (bounds.bottomCenter, .22),
      ]) {
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.scale(size.width * .39, math.min(38, size.height * .61));
        canvas.drawCircle(
          Offset.zero,
          1,
          Paint()
            ..shader = ui.Gradient.radial(Offset.zero, 1, [
              gold.withValues(alpha: strength),
              gold.withValues(alpha: 0),
            ]),
        );
        canvas.restore();
      }
      canvas.restore();
    }
    canvas.drawRRect(
      rim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..shader = ui.Gradient.linear(
          bounds.centerLeft,
          bounds.centerRight,
          [
            outline.withValues(alpha: .34),
            outline.withValues(alpha: day ? .36 : .64),
            outline.withValues(alpha: .23),
          ],
          const [0, .48, 1],
        ),
    );
    if (!day) {
      for (final (center, strength) in [
        (bounds.topCenter, .94),
        (bounds.bottomCenter, .74),
      ]) {
        final highlight = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
          ..shader = ui.Gradient.radial(center, size.width * .30, [
            const Color(0xFFFFE5AC).withValues(alpha: strength),
            gold.withValues(alpha: 0),
          ]);
        canvas.drawRRect(rim, highlight);
        canvas.drawRRect(
          rim,
          highlight
            ..strokeWidth = 1.15
            ..maskFilter = null,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TicketRim oldDelegate) =>
      oldDelegate.day != day || oldDelegate.outline != outline;
}

class _BookingSeatActions extends StatelessWidget {
  const _BookingSeatActions({
    required this.controller,
    required this.seat,
    required this.height,
    this.compact = false,
  });

  final StadiumController controller;
  final Seat seat;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = controller.statusOf(seat);
    final subtitle = compact || status == SeatStatus.selected
        ? status.label
        : '${status.label} · ${formatPrice(seat.price)}';
    return SizedBox(
      height: height,
      child: Material(
        color: colors.surfaceContainerHighest.withValues(alpha: .18),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                key: const Key('seat-details'),
                onTap: () => showSeatDetails(context, controller, seat),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    compact ? 9 : 12,
                    0,
                    compact ? 2 : 4,
                    0,
                  ),
                  child: Row(
                    spacing: compact ? 6 : 8,
                    children: [
                      SeatStatusMark(status: status),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 2,
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Text(
                                      seat.id,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        height: 1.2,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: compact ? 10 : 13,
                                  color: colors.onSurfaceVariant,
                                ),
                              ],
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 1.2,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Xem góc nhìn từ ghế',
              onPressed: () =>
                  showSeatDetails(context, controller, seat, preview: true),
              style: IconButton.styleFrom(
                fixedSize: const Size.square(44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
                foregroundColor: colors.primary,
              ),
              icon: const Icon(Icons.visibility_outlined, size: 19),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingSummary extends StatelessWidget {
  const _BookingSummary({
    required this.height,
    required this.stackTotal,
    required this.compact,
    required this.total,
    required this.selection,
    required this.expanded,
    required this.onExpanded,
  });

  static const _heading = 'Vé của bạn';
  static const _ticketSize = 23.0;
  static const _ticketGap = 13.0;
  static const _lineGap = 3.0;
  static const _lineHeight = 1.2;

  final double height;
  final bool stackTotal;
  final bool compact;
  final String? total;
  final String selection;
  final bool expanded;
  final ValueChanged<bool> onExpanded;

  static double _padding(bool compact) => compact ? 8 : 15;
  static double _arrowSize(bool compact) => compact ? 19 : 21;
  static double _arrowGap(bool compact) => compact ? 3 : 5;
  static double _totalGap(bool compact) => compact ? 6 : 8;

  static TextStyle _headingStyle(bool compact) => TextStyle(
    fontSize: compact ? 14 : 15,
    height: _lineHeight,
    fontWeight: FontWeight.w700,
    letterSpacing: compact ? 0 : null,
  );

  static TextStyle _selectionStyle(bool compact) => TextStyle(
    fontSize: compact ? 11 : 12,
    height: _lineHeight,
    letterSpacing: compact ? .05 : null,
  );

  static bool needsStackedTotal(
    BuildContext context,
    double width,
    bool compact,
    String selection,
    String total,
  ) {
    final base = Theme.of(context).textTheme.bodyMedium!;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final bold = MediaQuery.boldTextOf(context);
    double measure(String value, TextStyle style) => TextPainter.computeWidth(
      text: TextSpan(
        text: value,
        style: base.merge(
          bold ? style.copyWith(fontWeight: FontWeight.bold) : style,
        ),
      ),
      textScaler: scaler,
      textDirection: direction,
      maxLines: 1,
    );
    final contentWidth =
        width -
        2 * _padding(compact) -
        _arrowSize(compact) -
        _arrowGap(compact) -
        (compact ? 0 : _ticketSize + _ticketGap);
    final labelsWidth = math.max(
      measure(_heading, _headingStyle(compact)),
      measure(selection, _selectionStyle(compact)),
    );
    return labelsWidth +
            _totalGap(compact) +
            measure(total, _headingStyle(compact)) +
            1 >
        contentWidth;
  }

  static double preferredHeight(
    TextScaler scaler,
    bool compact,
    bool stackTotal,
  ) {
    final heading = scaler.scale(_headingStyle(compact).fontSize!);
    final lines =
        heading +
        scaler.scale(_selectionStyle(compact).fontSize!) +
        (stackTotal ? heading : 0);
    return math.max(
      62.0,
      8 + lines * _lineHeight + _lineGap * (stackTotal ? 2 : 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final amount = total;
    final price = amount == null
        ? null
        : Text(
            amount,
            style: _headingStyle(compact).copyWith(color: colors.primary),
          );

    Widget fit(Text text) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: text,
    );

    return SizedBox(
      height: height,
      child: InkWell(
        key: BookingSheet.toggleKey,
        onTap: () => onExpanded(!expanded),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: _padding(compact)),
          child: Row(
            children: [
              if (!compact) ...[
                Icon(
                  Icons.confirmation_number_outlined,
                  color: colors.primary,
                  size: _ticketSize,
                ),
                const SizedBox(width: _ticketGap),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: _lineGap,
                  children: [
                    fit(
                      Text(
                        _heading,
                        style: _headingStyle(compact)
                            .copyWith(color: colors.onSurface),
                      ),
                    ),
                    fit(
                      Text(
                        selection,
                        style: _selectionStyle(compact)
                            .copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                    if (stackTotal && price != null) fit(price),
                  ],
                ),
              ),
              if (!stackTotal && price != null) ...[
                SizedBox(width: _totalGap(compact)),
                price,
              ],
              SizedBox(width: _arrowGap(compact)),
              Icon(
                expanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                size: _arrowSize(compact),
                color: colors.onSurfaceVariant,
              ),
            ],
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
                            if (selected.length > 1)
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
