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

  static const arena = Color(0xFF111C1A);
  static const forest = Color(0xFF071C15);
  static const forestLight = Color(0xFF17372A);
  static const forestPanel = Color(0xFF102D22);
  static const giltOutline = Color(0xFF53624B);
  static const arenaEdge = Color(0xFF0C1514);
  static const arenaPanel = Color(0xFF192723);
  static const arenaLine = Color(0xFF384640);
  static const arenaMuted = Color(0xFFBECFC3);
  static const light = Color(0xFFF8D28A);
  static const selection = Color(0xFFF4AA4F);
  static const turf = Color(0xFF397851);
  static const turfStripe = Color(0xFF468C5A);

  static const grass = Color(0xFF345843);
  static const grassStripe = Color(0xFF41664D);
  static const pitchApron = Color(0xFFC9CDB5);
  static const fieldLine = Color(0xFFF0F1DF);

  static Color status(SeatStatus status) => switch (status) {
    SeatStatus.available => const Color(0xFFFFF2D8),
    SeatStatus.selected => selection,
    SeatStatus.booked => const Color(0xFF83928E),
    SeatStatus.locked => const Color(0xFF232C32),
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

  static Color deck(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFF87623A),
    SectionType.standard => const Color(0xFF365F68),
    SectionType.standing => const Color(0xFF614B68),
  };

  static Color deckLight(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFFF0C57D),
    SectionType.standard => const Color(0xFFA3D0D6),
    SectionType.standing => const Color(0xFFD1B2D8),
  };
}
