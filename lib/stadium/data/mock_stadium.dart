import 'dart:math' as math;
import 'dart:ui';

import '../domain/stadium.dart';

Stadium createMockStadium() {
  const diagonal = math.pi / 5.8;
  final sections = [
    StadiumSection(
      id: 'V1',
      type: SectionType.vip,
      center: const Offset(360, 111),
    ),
    StadiumSection(
      id: 'V2',
      type: SectionType.vip,
      center: const Offset(360, 549),
    ),
    StadiumSection(
      id: 'S1',
      type: SectionType.standard,
      center: const Offset(167, 151),
      angle: -diagonal,
    ),
    StadiumSection(
      id: 'S2',
      type: SectionType.standard,
      center: const Offset(553, 151),
      angle: diagonal,
    ),
    StadiumSection(
      id: 'S3',
      type: SectionType.standard,
      center: const Offset(553, 509),
      angle: -diagonal,
    ),
    StadiumSection(
      id: 'S4',
      type: SectionType.standard,
      center: const Offset(167, 509),
      angle: diagonal,
    ),
    StadiumSection(
      id: 'T1',
      type: SectionType.standing,
      center: const Offset(106, 330),
      angle: -math.pi / 2,
    ),
    StadiumSection(
      id: 'T2',
      type: SectionType.standing,
      center: const Offset(614, 330),
      angle: math.pi / 2,
    ),
  ];

  return Stadium(
    bounds: const Rect.fromLTWH(0, 0, 720, 660),
    sections: sections,
    seats: [
      for (final (sectionIndex, section) in sections.indexed)
        for (var slot = 0; slot < 25; slot++)
          Seat(
            section: section,
            row: 'ABCDE'[slot ~/ 5],
            number: slot % 5 + 1,
            localCenter: Offset(-54 + (slot % 5) * 27, -33 + (slot ~/ 5) * 21),
            bookingStatus: switch ((slot + sectionIndex * 3) % 11) {
              4 || 9 => BookingStatus.booked,
              7 => BookingStatus.locked,
              _ => BookingStatus.available,
            },
          ),
    ],
  );
}
