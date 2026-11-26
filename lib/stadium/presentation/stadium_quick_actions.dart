import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_palette.dart';
import '../state/stadium_controller.dart';
import 'currency.dart';

Future<StadiumSection?> pickStadiumSection(
  BuildContext context,
  StadiumController controller,
) {
  final type = controller.sectionFilter;
  final sections = controller.stadium.sections
      .where((section) => type == null || section.type == type)
      .toList(growable: false);
  final stands = {
    for (final stand in StadiumStand.values)
      stand: sections.where((section) => section.stand == stand).toList(),
  }..removeWhere((_, blocks) => blocks.isEmpty);
  return showModalBottomSheet<StadiumSection>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: .83,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetTitle(
              title: 'Chọn khán đài',
              subtitle: 'Chọn tầng để phóng tới trên sơ đồ.',
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                children: [
                  for (final entry in stands.entries) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 9, 6, 0),
                      child: Text(
                        entry.key.label,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final section in entry.value)
                      _sectionTile(context, controller, section),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _sectionTile(
  BuildContext context,
  StadiumController controller,
  StadiumSection section,
) {
  final available = controller.stadium.seats
      .where(
        (seat) =>
            seat.section == section &&
            controller.statusOf(seat) == SeatStatus.available,
      )
      .length;
  return ListTile(
    key: ValueKey('quick-section-${section.id}'),
    leading: _SectionMark(section: section),
    title: Text(
      '${section.tier.label} · ${section.type.label}',
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
    ),
    subtitle: Text(
      '$available vị trí còn trống',
      style: const TextStyle(fontSize: 12),
    ),
    trailing: const Icon(Icons.north_east_rounded, size: 17),
    onTap: () => Navigator.of(context).pop(section),
  );
}

Future<List<Seat>?> pickAdjacentSeats(
  BuildContext context,
  StadiumController controller,
) => showModalBottomSheet<List<Seat>>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) => _AdjacentSheet(controller: controller),
);

class _AdjacentSheet extends StatefulWidget {
  const _AdjacentSheet({required this.controller});

  final StadiumController controller;

  @override
  State<_AdjacentSheet> createState() => _AdjacentSheetState();
}

class _AdjacentSheetState extends State<_AdjacentSheet> {
  int _count = 2;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final seats = controller.suggestAdjacent(_count);
    final type = controller.sectionFilter;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetTitle(
              title: 'Tìm vị trí liền nhau',
              subtitle: type == null
                  ? 'Tìm theo giá thấp nhất trong các khu.'
                  : 'Tìm trong khu ${type.label} đang lọc.',
              padded: false,
            ),
            const SizedBox(height: 13),
            Wrap(
              spacing: 7,
              children: [
                for (var count = 1; count <= 5; count++)
                  ChoiceChip(
                    label: Text('$count'),
                    selected: count == _count,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _count = count),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (seats.isEmpty)
              const Text('Khu này chưa có đủ vị trí liền nhau.')
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    _SectionMark(section: seats.first.section),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${seats.first.section.stand.label} · ${seats.first.section.tier.label}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Hàng ${seats.first.row} · ${seats.map((seat) => seat.label).join(' · ')}',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatPrice(
                              seats.fold(
                                0,
                                (total, seat) => total + seat.price,
                              ),
                            ),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('accept-adjacent-seats'),
              onPressed: seats.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(seats),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text('Chọn $_count vị trí'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionMark extends StatelessWidget {
  const _SectionMark({required this.section});

  final StadiumSection section;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: StadiumPalette.zone(section.type),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      section.id,
      style: TextStyle(
        color: StadiumPalette.zoneInk(section.type),
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({
    required this.title,
    required this.subtitle,
    this.padded = true,
  });

  final String title;
  final String subtitle;
  final bool padded;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: padded ? 20 : 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
