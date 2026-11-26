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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: LayoutBuilder(
        builder: (context, space) {
          final compact = space.maxWidth < 330;
          final large = MediaQuery.textScalerOf(context).scale(11) >= 17;
          Widget action({
            required Key key,
            required IconData icon,
            required String label,
            required VoidCallback onPressed,
            bool active = false,
            int flex = 1,
          }) => Expanded(
            flex: flex,
            child: Tooltip(
              message: label,
              child: TextButton(
                key: key,
                onPressed: onPressed,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 48),
                  foregroundColor: active ? colors.primary : colors.onSurface,
                ),
                child: _ToolLabel(
                  icon: icon,
                  label: label,
                  compact: compact,
                  iconsOnly: compact && large,
                ),
              ),
            ),
          );

          return ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Row(
              children: [
                action(
                  key: const Key('pick-section'),
                  icon: Icons.stadium_outlined,
                  label: 'Khán đài',
                  onPressed: onPickSection,
                ),
                action(
                  key: const Key('find-adjacent'),
                  icon: Icons.event_seat_outlined,
                  label: compact ? 'Tìm ghế' : 'Tìm ghế liền nhau',
                  onPressed: onFindSeats,
                  flex: compact ? 1 : 2,
                ),
                action(
                  key: filterKey,
                  icon: Icons.tune_rounded,
                  label: controller.hasFilter ? 'Đang lọc' : 'Lọc',
                  active: controller.hasFilter,
                  onPressed: () => _openFilters(context),
                ),
                IconButton(
                  tooltip: night
                      ? 'Chuyển sang chế độ sáng'
                      : 'Chuyển sang chế độ tối',
                  onPressed: onToggleAppearance,
                  icon: Icon(
                    night
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 19,
                  ),
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ToolLabel extends StatelessWidget {
  const _ToolLabel({
    required this.icon,
    required this.label,
    required this.compact,
    required this.iconsOnly,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final bool iconsOnly;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: 17);
    if (iconsOnly) return glyph;
    final caption = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: compact ? 10 : 11,
        fontWeight: FontWeight.w600,
      ),
    );
    return compact
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [glyph, const SizedBox(height: 2), caption],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              glyph,
              const SizedBox(width: 5),
              Flexible(child: caption),
            ],
          );
  }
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              for (final status in SeatStatus.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SeatStatusMark(status: status),
                    const SizedBox(width: 4),
                    Text(
                      status.label,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.2,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class SeatStatusMark extends StatelessWidget {
  const SeatStatusMark({super.key, required this.status});

  final SeatStatus status;

  @override
  Widget build(BuildContext context) => Container(
    width: 11,
    height: 11,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: StadiumPalette.status(status),
      border: status == SeatStatus.available
          ? Border.all(color: Theme.of(context).colorScheme.outline)
          : null,
    ),
    child: switch (status) {
      SeatStatus.locked => const Icon(
        Icons.close,
        size: 8,
        color: StadiumPalette.onDark,
      ),
      SeatStatus.selected => const DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: StadiumPalette.arenaEdge,
        ),
        child: SizedBox.square(dimension: 3.5),
      ),
      _ => null,
    },
  );
}
