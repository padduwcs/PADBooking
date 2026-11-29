import 'dart:ui';

enum SectionType {
  vip('VIP', 1200000),
  standard('Standard', 600000),
  standing('Standing', 300000);

  const SectionType(this.label, this.price);

  final String label;
  final int price;
}

enum BookingStatus { available, booked, locked }

enum StadiumStand {
  a,
  b,
  c,
  d;

  String get code => name.toUpperCase();
  String get label => 'Khán đài $code';
}

enum StadiumTier {
  lower('Tầng dưới'),
  upper('Tầng trên');

  const StadiumTier(this.label);
  final String label;
}

enum SeatStatus {
  available('Còn trống'),
  selected('Đang chọn'),
  booked('Đã đặt'),
  locked('Bị khóa');

  const SeatStatus(this.label);
  final String label;
}

final class StadiumSection {
  static const rowLabels = 'ABCDE';
  static const positionsPerRow = 6;

  const StadiumSection({
    required this.id,
    required this.type,
    required this.stand,
    required this.tier,
  });

  final String id;
  final SectionType type;
  final StadiumStand stand;
  final StadiumTier tier;
}

final class Seat {
  Seat({
    required this.section,
    required this.row,
    required this.number,
    required this.worldCenter,
    required this.bookingStatus,
  }) : label = number.toString().padLeft(2, '0'),
       id = '${section.id}-$row${number.toString().padLeft(2, '0')}';

  static const radius = 6.0;
  final StadiumSection section;
  final String row;
  final int number;
  final String label;
  final String id;
  final Offset worldCenter;
  final BookingStatus bookingStatus;

  int get price => section.type.price;
  String get positionLabel =>
      section.type == SectionType.standing ? 'Vị trí' : 'Ghế';
}

final class Stadium {
  Stadium({
    required this.bounds,
    required Iterable<StadiumSection> sections,
    required Iterable<Seat> seats,
  }) : sections = List.unmodifiable(sections),
       seats = List.unmodifiable(seats),
       byId = Map.unmodifiable({for (final seat in seats) seat.id: seat});

  final Rect bounds;
  final List<StadiumSection> sections;
  final List<Seat> seats;
  final Map<String, Seat> byId;
}
