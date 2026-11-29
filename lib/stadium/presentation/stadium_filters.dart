import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/stadium_controller.dart';

class StadiumFilters extends StatelessWidget {
  const StadiumFilters({
    super.key,
    required this.controller,
    required this.onPickSection,
    required this.onFindSeats,
    required this.onToggleAppearance,
  });

  static const filterKey = Key('stadium-filter');
  static const applyKey = Key('apply-stadium-filter');

  final StadiumController controller;
  final VoidCallback onPickSection;
  final VoidCallback onFindSeats;
  final VoidCallback onToggleAppearance;

  void _openFilters(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (_) => _FilterSheet(
        section: controller.sectionFilter,
        status: controller.statusFilter,
        onApply: (section, status) =>
            controller.setFilters(section: section, status: status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final night = colors.brightness == Brightness.dark;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _action(
            key: const Key('pick-section'),
            icon: Icons.stadium_outlined,
            label: 'Khán đài',
            colors: colors,
            onPressed: onPickSection,
          ),
          _action(
            key: const Key('find-adjacent'),
            icon: Icons.event_seat_outlined,
            label: 'Tìm ghế liền nhau',
            colors: colors,
            onPressed: onFindSeats,
          ),
          _action(
            key: filterKey,
            icon: Icons.tune_rounded,
            label: controller.hasFilter ? 'Đang lọc' : 'Lọc',
            colors: colors,
            active: controller.hasFilter,
            onPressed: () => _openFilters(context),
          ),
          _action(
            icon: night ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            label: night ? 'Chuyển sang chế độ sáng' : 'Chuyển sang chế độ tối',
            colors: colors,
            onPressed: onToggleAppearance,
          ),
        ],
      ),
    );
  }

  Widget _action({
    Key? key,
    required IconData icon,
    required String label,
    required ColorScheme colors,
    required VoidCallback onPressed,
    bool active = false,
  }) => IconButton(
    key: key,
    tooltip: label,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(44),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: active
          ? colors.onPrimaryContainer
          : colors.onSurfaceVariant,
      backgroundColor: active ? colors.primaryContainer : null,
    ),
    icon: Ink(
      width: 35,
      height: 35,
      decoration: BoxDecoration(
        gradient: active
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors.brightness == Brightness.dark
                    ? const [
                        Color(0xFF2E4B3B),
                        Color(0xFF163629),
                        Color(0xFF10291F),
                      ]
                    : [colors.surface, colors.surfaceContainerHighest],
              ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active
              ? colors.primary
              : Color.lerp(
                  colors.outlineVariant,
                  colors.primary,
                  colors.brightness == Brightness.dark ? .28 : .08,
                )!,
          width: .8,
        ),
      ),
      child: Icon(icon, size: 19),
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.section,
    required this.status,
    required this.onApply,
  });

  final SectionType? section;
  final SeatStatus? status;
  final void Function(SectionType?, SeatStatus?) onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late SectionType? _section = widget.section;
  late SeatStatus? _status = widget.status;

  Widget _option(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onSelect,
    Widget? icon,
  }) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: selected ? colors.onPrimaryContainer : colors.onSurface,
        ),
      ),
      selected: selected,
      selectedColor: colors.primaryContainer,
      showCheckmark: false,
      labelPadding: const EdgeInsets.symmetric(horizontal: 3),
      avatar: icon,
      onSelected: (_) => onSelect(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = theme.brightness == Brightness.light;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bộ lọc', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Text('Loại khu', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final type in [null, ...SectionType.values])
                        _option(
                          context,
                          label: type?.label ?? 'Tất cả',
                          selected: _section == type,
                          icon: type == null
                              ? null
                              : Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: day
                                      ? StadiumPalette.zoneInk(type)
                                      : StadiumPalette.deckLight(type),
                                ),
                          onSelect: () => setState(() => _section = type),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('Trạng thái', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final status in [null, ...SeatStatus.values])
                        _option(
                          context,
                          label: status?.label ?? 'Mọi trạng thái',
                          selected: _status == status,
                          icon: status == null
                              ? null
                              : SeatStatusMark(status: status),
                          onSelect: () => setState(() => _status = status),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          OverflowBar(
            spacing: 10,
            overflowSpacing: 3,
            alignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _section == null && _status == null
                    ? null
                    : () => setState(() {
                        _section = null;
                        _status = null;
                      }),
                child: const Text('Đặt lại', textAlign: TextAlign.center),
              ),
              FilledButton(
                key: StadiumFilters.applyKey,
                onPressed: () {
                  widget.onApply(_section, _status);
                  Navigator.of(context).pop();
                },
                child: const Text('Áp dụng', textAlign: TextAlign.center),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class StadiumLegend extends StatelessWidget {
  const StadiumLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final day = colors.brightness == Brightness.light;
    final labelStyle = TextStyle(
      fontSize: 11,
      height: 1.2,
      color: colors.onSurface,
    );
    Widget entry(SeatStatus status) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          SeatStatusMark(status: status, size: 12),
          Text(status.label, style: labelStyle),
        ],
      ),
    );
    Widget group(SeatStatus top, SeatStatus bottom) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [entry(top), entry(bottom)],
    );

    return Center(
      heightFactor: 1,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                group(SeatStatus.available, SeatStatus.booked),
                SizedBox(
                  width: 1,
                  height: 28,
                  child: ColoredBox(
                    color: colors.outline.withValues(alpha: .44),
                  ),
                ),
                group(SeatStatus.selected, SeatStatus.locked),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                for (final type in SectionType.values)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: day
                              ? StadiumPalette.zone(type)
                              : StadiumPalette.deck(type),
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(
                            color: day
                                ? StadiumPalette.zoneInk(type)
                                : StadiumPalette.deckLight(type),
                            width: .8,
                          ),
                        ),
                      ),
                      Text(type.label, style: labelStyle),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SeatStatusMark extends StatelessWidget {
  const SeatStatusMark({super.key, required this.status, this.size = 11});

  final SeatStatus status;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: StadiumPalette.status(status),
      border: status == SeatStatus.available
          ? Border.all(color: Theme.of(context).colorScheme.outline)
          : null,
    ),
    child: switch (status) {
      SeatStatus.locked => Icon(
        Icons.close,
        size: size - 3,
        color: StadiumPalette.onDark,
      ),
      SeatStatus.selected => DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: StadiumPalette.arenaEdge,
        ),
        child: SizedBox.square(dimension: size * .32),
      ),
      _ => null,
    },
  );
}
