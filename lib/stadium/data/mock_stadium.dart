import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';

Stadium createMockStadium() {
  // Keep inventory order, IDs, prices and status seeds for restored bookings.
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
        for (var slot = 0; slot < 25; slot++)
          Seat(
            section: section,
            row: 'ABCDE'[slot ~/ 5],
            number: slot % 5 + 1,
            worldCenter: StadiumGeometry.seatCenter(
              section,
              slot ~/ 5,
              slot % 5,
            ),
            bookingStatus: switch ((slot + sectionIndex * 3) % 11) {
              4 || 9 => BookingStatus.booked,
              7 => BookingStatus.locked,
              _ => BookingStatus.available,
            },
          ),
    ],
  );
}
