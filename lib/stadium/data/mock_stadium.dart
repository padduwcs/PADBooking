import 'dart:math' as math;

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';

Stadium createMockStadium() {
  // Keep the inventory order and IDs stable for restored bookings.
  final sections = [
    for (final (id, type, eighthTurn) in [
      ('V1', SectionType.vip, -2),
      ('V2', SectionType.vip, 2),
      ('S1', SectionType.standard, -3),
      ('S2', SectionType.standard, -1),
      ('S3', SectionType.standard, 1),
      ('S4', SectionType.standard, 3),
      ('T1', SectionType.standing, 4),
      ('T2', SectionType.standing, 0),
    ])
      StadiumSection(
        id: id,
        type: type,
        angle: eighthTurn * math.pi / 4,
        center: StadiumGeometry.ringPoint(eighthTurn * math.pi / 4, .5),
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
