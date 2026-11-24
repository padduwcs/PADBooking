import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/stadium_controller.dart';

class StadiumFilters extends StatelessWidget {
  const StadiumFilters({
    super.key,
    required this.controller,
    required this.showZoneMarks,
  });

  static const statusKey = Key('status-filter');

  final StadiumController controller;
  final bool showZoneMarks;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final type in [null, ...SectionType.values])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(type?.label ?? 'Tất cả'),
                        selected: controller.sectionFilter == type,
                        onSelected: (selected) =>
                            controller.setSectionFilter(selected ? type : null),
                        showCheckmark: false,
                        backgroundColor: Colors.white,
                        selectedColor: const Color(0xFFE6EEFF),
                        avatar: type == null || !showZoneMarks
                            ? null
                            : Icon(
                                Icons.circle,
                                size: 8,
                                color: StadiumPalette.zoneInk(type)
                                    .withValues(alpha: .85),
                              ),
                        side: BorderSide(
                          color: controller.sectionFilter == type
                              ? const Color(0xFFBACDFC)
                              : StadiumPalette.border,
                        ),
                        labelPadding: const EdgeInsets.symmetric(horizontal: 1),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: controller.sectionFilter == type
                              ? const Color(0xFF1945AE)
                              : StadiumPalette.muted,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            key: statusKey,
            tooltip: 'Lọc trạng thái',
            initialValue: controller.statusFilter?.name ?? 'all',
            onSelected: (value) => controller.setStatusFilter(
              SeatStatus.values
                  .where((status) => status.name == value)
                  .firstOrNull,
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Mọi trạng thái')),
              for (final status in SeatStatus.values)
                PopupMenuItem(value: status.name, child: Text(status.label)),
            ],
            child: Ink(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: controller.statusFilter == null
                    ? Colors.white
                    : const Color(0xFFE6EEFF),
                border: Border.all(color: StadiumPalette.border),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.tune_rounded,
                size: 19,
                color: controller.statusFilter == null
                    ? StadiumPalette.muted
                    : StadiumPalette.blue,
              ),
            ),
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
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 13,
      runSpacing: 5,
      children: [
        for (final status in SeatStatus.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 11,
                height: 11,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: StadiumPalette.status(status),
                ),
                child: switch (status) {
                  SeatStatus.locked => const Icon(
                    Icons.close,
                    size: 8,
                    color: Colors.white,
                  ),
                  SeatStatus.selected => const DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: SizedBox.square(dimension: 4),
                  ),
                  _ => null,
                },
              ),
              const SizedBox(width: 4),
              Text(
                status.label,
                style: const TextStyle(
                  fontSize: 10.5,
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
