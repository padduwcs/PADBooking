import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:stadium_booking/stadium/data/mock_stadium.dart';
import 'package:stadium_booking/stadium/domain/stadium.dart';
import 'package:stadium_booking/stadium/domain/stadium_geometry.dart';
import 'package:stadium_booking/stadium/state/stadium_controller.dart';

void main() {
  late Stadium stadium;
  late StadiumController controller;

  setUp(() {
    stadium = createMockStadium();
    controller = StadiumController(stadium);
  });

  tearDown(() => controller.dispose());

  test('mock has 240 stable positions in four stands with two tiers', () {
    expect(stadium.seats, hasLength(240));
    expect(stadium.byId, hasLength(240));
    expect(stadium.sections, hasLength(8));
    for (final stand in StadiumStand.values) {
      final blocks = stadium.sections.where(
        (section) => section.stand == stand,
      );
      expect(blocks, hasLength(2));
      expect(
        blocks.map((section) => section.tier).toSet(),
        StadiumTier.values.toSet(),
      );
    }
    final geometry = StadiumSectionGeometry(stadium);
    for (final (sectionIndex, section) in stadium.sections.indexed) {
      expect(
        stadium.seats.where((seat) => seat.section == section),
        hasLength(30),
      );
      for (final (rowIndex, row)
          in StadiumSection.rowLabels.split('').indexed) {
        for (var number = 1; number <= 5; number++) {
          final legacy = stadium.byId['${section.id}-${row}0$number']!;
          final status =
              switch ((rowIndex * 5 + number - 1 + sectionIndex * 3) % 11) {
                4 || 9 => BookingStatus.booked,
                7 => BookingStatus.locked,
                _ => BookingStatus.available,
              };
          expect(legacy.bookingStatus, status);
        }
        expect(stadium.byId['${section.id}-${row}06']?.number, 6);
        final positions = [
          for (
            var number = 1;
            number <= StadiumSection.positionsPerRow;
            number++
          )
            stadium
                .byId['${section.id}-$row${number.toString().padLeft(2, '0')}']!
                .worldCenter,
        ];
        final steps = [
          for (var i = 1; i < positions.length; i++)
            (positions[i] - positions[i - 1]).distance,
        ];
        const half = StadiumGeometry.halfStandAngle;
        final fullRow = StadiumGeometry.arc(
          StadiumGeometry.angleOf(section.stand) - half,
          half * 2,
          StadiumGeometry.rowDepth(section.tier, rowIndex),
        ).computeMetrics().single.length;
        expect(
          steps.reduce((a, b) => a + b) / fullRow,
          inInclusiveRange(.71, .86),
        );
        expect(
          steps.reduce(math.min) / steps.reduce(math.max),
          greaterThan(.95),
        );
        final marker = StadiumGeometry.rowLabelCenter(section, rowIndex);
        expect(geometry.at(marker), section);
        for (final seat in stadium.seats) {
          expect(
            (seat.worldCenter - marker).distance,
            greaterThan(Seat.radius + StadiumGeometry.rowLabelRadius + .5),
            reason: '${section.id} row $row must clear seat ${seat.id}',
          );
        }
      }
      final code = StadiumGeometry.sectionLabelCenter(section);
      expect(geometry.at(code), section);
      for (final seat in stadium.seats) {
        expect(
          (seat.worldCenter - code).distance,
          greaterThan(Seat.radius + StadiumGeometry.sectionLabelRadius),
          reason: '${section.id} code must clear seat ${seat.id}',
        );
      }
    }
    for (final (type, count) in [
      (SectionType.vip, 60),
      (SectionType.standard, 120),
      (SectionType.standing, 60),
    ]) {
      expect(
        stadium.seats.where((seat) => seat.section.type == type),
        hasLength(count),
      );
    }
    final another = createMockStadium();
    for (final seat in stadium.seats) {
      expect(stadium.bounds.contains(seat.worldCenter), isTrue);
      final badge = StadiumGeometry.standLabelBounds(seat.section.stand);
      expect(
        (badge.center - seat.worldCenter).distance,
        greaterThan(badge.width / 2 + Seat.radius),
        reason: '${seat.id} must clear the stand label at any angle',
      );
      for (final edge in [
        const Offset(Seat.radius, 0),
        const Offset(-Seat.radius, 0),
        const Offset(0, Seat.radius),
        const Offset(0, -Seat.radius),
      ]) {
        expect(
          geometry.shapes[seat.section]!.contains(seat.worldCenter + edge),
          isTrue,
        );
      }
      expect(seat.price, greaterThan(0));
      expect(another.byId[seat.id]!.worldCenter, seat.worldCenter);
      expect(another.byId[seat.id]!.bookingStatus, seat.bookingStatus);
    }
    expect(
      stadium.seats.map((seat) => seat.bookingStatus).toSet(),
      BookingStatus.values.toSet(),
    );
    final positions = stadium.seats;
    for (var index = 0; index < positions.length; index++) {
      final seat = positions[index];
      for (final neighbor in positions.skip(index + 1)) {
        expect(
          (seat.worldCenter - neighbor.worldCenter).distanceSquared,
          greaterThan(14.8 * 14.8),
          reason: '${seat.id} and ${neighbor.id} must leave a touch gap',
        );
      }
    }
  });

  test('selection is unique, reversible and independent per seat', () {
    final first = stadium.byId['V1-A01']!;
    final second = stadium.byId['S1-A01']!;
    controller.activate(first);
    controller.activate(second);
    expect(controller.selected.map((seat) => seat.id), [first.id, second.id]);
    expect(controller.total, 1800000);
    controller.activate(first);
    expect(controller.statusOf(first), SeatStatus.available);
    expect(controller.statusOf(second), SeatStatus.selected);
    controller.remove(second);
    expect(controller.total, 0);
  });

  test('booked and locked positions can be inspected but never selected', () {
    for (final seat in stadium.seats.where(
      (seat) => seat.bookingStatus != BookingStatus.available,
    )) {
      final before = controller.statusOf(seat);
      controller.activate(seat);
      expect(controller.focused, seat);
      expect(controller.statusOf(seat), before);
    }
    expect(controller.selected, isEmpty);
    expect(controller.confirmBooking(), isNull);
  });

  test('zone and status filters intersect and preserve hidden selections', () {
    controller.activate(stadium.byId['V1-A01']!);
    controller.setSectionFilter(SectionType.standing);
    expect(controller.matchingCount, 60);
    controller.setStatusFilter(SeatStatus.selected);
    expect(controller.matchingCount, 0);
    expect(controller.selectedCount, 1);
    controller.clearFilters();
    expect(controller.matchingCount, 240);
    expect(controller.selectedCount, 1);
  });

  test('confirmation sets booked and restoration recovers session state', () {
    final first = stadium.byId['V1-A01']!;
    final second = stadium.byId['V1-A02']!;
    controller.activate(first);
    final receipt = controller.confirmBooking()!;
    expect(receipt.count, 1);
    expect(receipt.total, 1200000);
    expect(controller.selected, isEmpty);
    controller.activate(first);
    expect(controller.statusOf(first), SeatStatus.booked);
    controller.activate(second);
    controller.setSectionFilter(SectionType.vip);
    controller.setStatusFilter(SeatStatus.selected);
    controller.focus(second);

    final restored = StadiumController(stadium);
    addTearDown(restored.dispose);
    restored.restore(controller.restorationState);
    expect(restored.statusOf(first), SeatStatus.booked);
    expect(restored.statusOf(second), SeatStatus.selected);
    expect(restored.sectionFilter, SectionType.vip);
    expect(restored.statusFilter, SeatStatus.selected);
    expect(restored.focused, second);
  });

  test(
    'adjacent suggestions respect the tier, gaps and current availability',
    () {
      final lowest = controller.suggestAdjacent(2);
      expect(lowest.first.section.type, SectionType.standing);
      controller.setSectionFilter(SectionType.vip);
      final group = controller.suggestAdjacent(3);
      expect(group, hasLength(3));
      expect(
        group.every((seat) => seat.section.type == SectionType.vip),
        isTrue,
      );
      expect(
        group.map((seat) => (seat.section, seat.row)).toSet(),
        hasLength(1),
      );
      expect(group.last.number - group.first.number, 2);

      final locked = stadium.seats.firstWhere(
        (seat) => seat.bookingStatus == BookingStatus.locked,
      );
      expect(controller.selectAvailableGroup([...group, locked]), isFalse);
      expect(controller.selected, isEmpty);
      expect(controller.selectAvailableGroup(group), isTrue);
      expect(controller.selectAvailableGroup(group), isFalse);
      expect(controller.selected, group);
      expect(controller.focused, group[1]);
      expect(controller.total, 3600000);
      expect(controller.suggestAdjacent(3).any(group.contains), isFalse);
      expect(controller.suggestAdjacent(0), isEmpty);
    },
  );
}
