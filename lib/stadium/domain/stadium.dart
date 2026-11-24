import 'dart:math' as math;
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

enum SeatStatus {
  available('Còn trống'),
  selected('Đang chọn'),
  booked('Đã đặt'),
  locked('Bị khóa');

  const SeatStatus(this.label);
  final String label;
}

final class StadiumSection {
  StadiumSection({
    required this.id,
    required this.type,
    required this.center,
    this.angle = 0,
  }) : _cos = math.cos(angle),
       _sin = math.sin(angle);

  static const bounds = Rect.fromLTRB(-78, -65, 78, 63);
  static const cornerRadius = 12.0;

  final String id;
  final SectionType type;
  final Offset center;
  final double angle;
  final double _cos;
  final double _sin;

  Offset toWorld(Offset local) =>
      center +
      Offset(
        local.dx * _cos - local.dy * _sin,
        local.dx * _sin + local.dy * _cos,
      );

  Offset toLocal(Offset world) {
    final point = world - center;
    return Offset(
      point.dx * _cos + point.dy * _sin,
      -point.dx * _sin + point.dy * _cos,
    );
  }
}

final class Seat {
  Seat({
    required this.section,
    required this.row,
    required this.number,
    required this.localCenter,
    required this.bookingStatus,
  }) : worldCenter = section.toWorld(localCenter),
       label = number.toString().padLeft(2, '0'),
       id = '${section.id}-$row${number.toString().padLeft(2, '0')}';

  static const radius = 7.6;
  final StadiumSection section;
  final String row;
  final int number;
  final String label;
  final String id;
  final Offset localCenter;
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
