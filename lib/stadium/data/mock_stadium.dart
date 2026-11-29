import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';

Stadium createMockStadium() {
  const sections = [
    StadiumSection(
      id: 'V1',
      type: SectionType.vip,
      stand: StadiumStand.a,
      tier: StadiumTier.lower,
    ),
    StadiumSection(
      id: 'V2',
      type: SectionType.vip,
      stand: StadiumStand.c,
      tier: StadiumTier.lower,
    ),
    StadiumSection(
      id: 'S1',
      type: SectionType.standard,
      stand: StadiumStand.a,
      tier: StadiumTier.upper,
    ),
    StadiumSection(
      id: 'S2',
      type: SectionType.standard,
      stand: StadiumStand.b,
      tier: StadiumTier.upper,
    ),
    StadiumSection(
      id: 'S3',
      type: SectionType.standard,
      stand: StadiumStand.c,
      tier: StadiumTier.upper,
    ),
    StadiumSection(
      id: 'S4',
      type: SectionType.standard,
      stand: StadiumStand.d,
      tier: StadiumTier.upper,
    ),
    StadiumSection(
      id: 'T1',
      type: SectionType.standing,
      stand: StadiumStand.d,
      tier: StadiumTier.lower,
    ),
    StadiumSection(
      id: 'T2',
      type: SectionType.standing,
      stand: StadiumStand.b,
      tier: StadiumTier.lower,
    ),
  ];

  return Stadium(
    bounds: StadiumGeometry.bounds,
    sections: sections,
    seats: [
      for (final (sectionIndex, section) in sections.indexed)
        for (var row = 0; row < StadiumSection.rowLabels.length; row++)
          for (final (column, center) in StadiumGeometry.rowSeats(
            section,
            row,
          ).indexed)
            Seat(
              section: section,
              row: StadiumSection.rowLabels[row],
              number: column + 1,
              worldCenter: center,
              bookingStatus: _bookingStatus(sectionIndex, row, column),
            ),
    ],
  );
}

BookingStatus _bookingStatus(int section, int row, int column) {
  // Preserve the original five positions in each row for restored bookings.
  const originalRowWidth = 5;
  final slot = column < originalRowWidth
      ? row * originalRowWidth + column
      : StadiumSection.rowLabels.length * originalRowWidth + row;
  return switch ((slot + section * 3) % 11) {
    4 || 9 => BookingStatus.booked,
    7 => BookingStatus.locked,
    _ => BookingStatus.available,
  };
}
