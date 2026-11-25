import 'dart:ui';

import '../domain/stadium.dart';

abstract final class StadiumPalette {
  static const dark = Color(0xFF180D09);
  static const gold = Color(0xFFF2C982);
  static const copper = Color(0xFFDE8F46);
  static const onDark = Color(0xFFFFF7E9);
  static const mutedOnDark = Color(0xFFDCC4AA);

  static const background = Color(0xFFF7F0E5);
  static const paper = Color(0xFFFFFAF2);
  static const map = Color(0xFFF0E6D7);
  static const ink = Color(0xFF33221A);
  static const muted = Color(0xFF705C50);
  static const border = Color(0xFFDCCBB8);
  static const accent = Color(0xFF9A451E);
  static const accentWash = Color(0xFFF2DFCA);
  static const bronze = Color(0xFF8F623D);
  static const roof = Color(0xFFDAB17B);
  static const roofEdge = Color(0xFF895831);
  static const roofHighlight = Color(0xFFF4D7A3);
  static const concourse = Color(0xFFE9DDCA);

  static const grass = Color(0xFF345843);
  static const grassStripe = Color(0xFF41664D);
  static const pitchApron = Color(0xFFC9CDB5);
  static const fieldLine = Color(0xFFF0F1DF);

  static Color status(SeatStatus status) => switch (status) {
    SeatStatus.available => paper,
    SeatStatus.selected => accent,
    SeatStatus.booked => const Color(0xFFA69A8A),
    SeatStatus.locked => const Color(0xFF5B4C44),
  };

  static Color zone(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFFECD4AC),
    SectionType.standard => const Color(0xFFD9DED0),
    SectionType.standing => const Color(0xFFDDD6E0),
  };

  static Color zoneInk(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFF805229),
    SectionType.standard => const Color(0xFF4F634D),
    SectionType.standing => const Color(0xFF685775),
  };
}
