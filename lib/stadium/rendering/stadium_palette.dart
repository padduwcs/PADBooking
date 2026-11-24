import 'dart:ui';

import '../domain/stadium.dart';

abstract final class StadiumPalette {
  static const blue = Color(0xFF2459E0);
  static const ink = Color(0xFF132545);
  static const muted = Color(0xFF526581);
  static const border = Color(0xFFDCE5F1);
  static const background = Color(0xFFF7F9FD);
  static const map = Color(0xFFEDF4FD);

  static Color status(SeatStatus status) => switch (status) {
    SeatStatus.available => const Color(0xFF5A94DE),
    SeatStatus.selected => blue,
    SeatStatus.booked => const Color(0xFFADB9CA),
    SeatStatus.locked => const Color(0xFF657087),
  };

  static Color zone(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFFE7E0FC),
    SectionType.standard => const Color(0xFFDFEBFF),
    SectionType.standing => const Color(0xFFD9F2EE),
  };

  static Color zoneInk(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFF5836A0),
    SectionType.standard => const Color(0xFF234F93),
    SectionType.standing => const Color(0xFF175C5B),
  };
}
