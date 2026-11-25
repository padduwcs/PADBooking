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
  });

  static const statusKey = Key('status-filter');

  final StadiumController controller;
  final VoidCallback onPickSection;
  final VoidCallback onFindSeats;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _action(
                key: const Key('pick-section'),
                icon: Icons.stadium_outlined,
                label: 'Khán đài',
                onPressed: onPickSection,
              ),
            ),
            const SizedBox(height: 20, child: VerticalDivider(width: 1)),
            Expanded(
              child: _action(
                key: const Key('find-adjacent'),
                icon: Icons.event_seat_outlined,
                label: 'Tìm ghế',
                onPressed: onFindSeats,
              ),
            ),
            const SizedBox(height: 20, child: VerticalDivider(width: 1)),
            Expanded(child: _StatusFilter(controller: controller)),
          ],
        ),
        const Divider(height: 1),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            children: [
              for (final type in [null, ...SectionType.values])
                Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: ChoiceChip(
                    label: Text(type?.label ?? 'Tất cả'),
                    selected: controller.sectionFilter == type,
                    onSelected: (selected) =>
                        controller.setSectionFilter(selected ? type : null),
                    showCheckmark: false,
                    backgroundColor: Colors.transparent,
                    selectedColor: StadiumPalette.dark,
                    visualDensity: VisualDensity.compact,
                    avatar: type == null
                        ? null
                        : Icon(
                            Icons.circle,
                            size: 7,
                            color: controller.sectionFilter == type
                                ? StadiumPalette.zone(type)
                                : StadiumPalette.zoneInk(type),
                          ),
                    side: BorderSide(
                      color: controller.sectionFilter == type
                          ? StadiumPalette.dark
                          : StadiumPalette.border,
                    ),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                    labelStyle: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: controller.sectionFilter == type
                          ? StadiumPalette.onDark
                          : StadiumPalette.ink,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _action({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) => TextButton(
    key: key,
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: StadiumPalette.ink,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      shape: const RoundedRectangleBorder(),
    ),
    child: _ToolLabel(icon: icon, label: label),
  );
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.controller});

  final StadiumController controller;

  @override
  Widget build(BuildContext context) {
    final status = controller.statusFilter;
    return PopupMenuButton<String>(
      key: StadiumFilters.statusKey,
      tooltip: 'Lọc trạng thái',
      initialValue: status?.name ?? 'all',
      onSelected: (value) => controller.setStatusFilter(
        SeatStatus.values.where((status) => status.name == value).firstOrNull,
      ),
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'all', child: Text('Mọi trạng thái')),
        for (final status in SeatStatus.values)
          PopupMenuItem(value: status.name, child: Text(status.label)),
      ],
      child: SizedBox(
        height: 48,
        child: Center(
          child: _ToolLabel(
            icon: Icons.tune_rounded,
            label: 'Lọc',
            color: status == null ? StadiumPalette.ink : StadiumPalette.accent,
          ),
        ),
      ),
    );
  }
}

class _ToolLabel extends StatelessWidget {
  const _ToolLabel({
    required this.icon,
    required this.label,
    this.color = StadiumPalette.ink,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, size: 17, color: color),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    ],
  );
}

class StadiumLegend extends StatelessWidget {
  const StadiumLegend({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    child: Wrap(
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: 11,
      runSpacing: 7,
      children: [
        for (final status in SeatStatus.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SeatStatusMark(status: status),
              const SizedBox(width: 4),
              Text(
                status.label,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: StadiumPalette.muted,
                ),
              ),
            ],
          ),
      ],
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
          ? Border.all(color: StadiumPalette.muted)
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
          color: StadiumPalette.onDark,
        ),
        child: SizedBox.square(dimension: 3.5),
      ),
      _ => null,
    },
  );
}
