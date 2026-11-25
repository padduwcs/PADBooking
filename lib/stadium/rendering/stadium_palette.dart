import 'dart:ui';

import '../domain/stadium.dart';

abstract final class StadiumPalette {
  static const background = Color(0xFFF6F3ED);
  static const paper = Color(0xFFFCFAF5);
  static const map = Color(0xFFEEEAE0);
  static const ink = Color(0xFF242822);
  static const muted = Color(0xFF5D6258);
  static const border = Color(0xFFD9D4C8);
  static const accent = Color(0xFF993F20);
  static const accentWash = Color(0xFFF5E1D2);
  static const bronze = Color(0xFF93684C);
  static const roof = Color(0xFFD9B987);
  static const roofEdge = Color(0xFF9B6E42);
  static const roofHighlight = Color(0xFFF3DCAF);
  static const concourse = Color(0xFFE8E0D0);
  static const dark = Color(0xFF262922);
  static const onDark = Color(0xFFF9F5EA);
  static const mutedOnDark = Color(0xFFCEC8B9);

  static const grass = Color(0xFF3F694F);
  static const grassStripe = Color(0xFF4A7558);
  static const fieldLine = Color(0xFFE4EADD);

  static Color status(SeatStatus status) => switch (status) {
    SeatStatus.available => paper,
    SeatStatus.selected => accent,
    SeatStatus.booked => const Color(0xFF99998D),
    SeatStatus.locked => const Color(0xFF53584F),
  };

  static Color zone(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFFE9DBC1),
    SectionType.standard => const Color(0xFFD7DFD1),
    SectionType.standing => const Color(0xFFD7DFE4),
  };

  static Color zoneInk(SectionType type) => switch (type) {
    SectionType.vip => const Color(0xFF795537),
    SectionType.standard => const Color(0xFF49644D),
    SectionType.standing => const Color(0xFF486171),
  };
}
