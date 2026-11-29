import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../domain/stadium.dart';

class StadiumController extends ChangeNotifier {
  StadiumController(this.stadium);

  final Stadium stadium;
  final _selectedIds = <String>{};
  final _bookedIds = <String>{};
  SectionType? _sectionFilter;
  SeatStatus? _statusFilter;
  Seat? _focused;

  SectionType? get sectionFilter => _sectionFilter;
  SeatStatus? get statusFilter => _statusFilter;
  Seat? get focused => _focused;
  Iterable<Seat> get selected => _selectedIds.map((id) => stadium.byId[id]!);
  int get selectedCount => _selectedIds.length;
  int get total => selected.fold(0, (amount, seat) => amount + seat.price);
  int get matchingCount => stadium.seats.where(matches).length;
  bool get hasFilter => _sectionFilter != null || _statusFilter != null;

  Iterable<StadiumSection> viewedSections(
    StadiumStand? stand,
    StadiumSection? section,
  ) {
    if (stand == null) return const [];
    if (section != null && section.stand == stand) return [section];
    return stadium.sections.where(
      (section) =>
          section.stand == stand &&
          (_sectionFilter == null || section.type == _sectionFilter),
    );
  }

  SeatStatus statusOf(Seat seat) {
    if (_selectedIds.contains(seat.id)) return SeatStatus.selected;
    if (_bookedIds.contains(seat.id)) return SeatStatus.booked;
    return switch (seat.bookingStatus) {
      BookingStatus.available => SeatStatus.available,
      BookingStatus.booked => SeatStatus.booked,
      BookingStatus.locked => SeatStatus.locked,
    };
  }

  bool matches(Seat seat) =>
      (_sectionFilter == null || seat.section.type == _sectionFilter) &&
      (_statusFilter == null || statusOf(seat) == _statusFilter);

  bool isSeatVisible(Seat seat, {SeatStatus? status}) {
    if (seat == _focused) return true;
    if (_sectionFilter != null && seat.section.type != _sectionFilter) {
      return false;
    }
    final current = status ?? statusOf(seat);
    return _statusFilter == null ||
        current == _statusFilter ||
        current == SeatStatus.selected;
  }

  List<Seat> suggestAdjacent(int count) {
    if (count < 1 || count > 5) return const [];
    final rows = <(StadiumSection, String), List<Seat>>{};
    for (final seat in stadium.seats) {
      if (statusOf(seat) != SeatStatus.available ||
          (_sectionFilter != null && seat.section.type != _sectionFilter)) {
        continue;
      }
      (rows[(seat.section, seat.row)] ??= []).add(seat);
    }

    List<Seat> best = const [];
    int? bestScore;
    for (final row in rows.values) {
      row.sort((a, b) => a.number.compareTo(b.number));
      for (var start = 0; start + count <= row.length; start++) {
        final first = row[start];
        final last = row[start + count - 1];
        if (last.number - first.number != count - 1) continue;
        // Prefer the lower tier price, then a central row and central seats.
        final score =
            first.price * 100 +
            (first.row.codeUnitAt(0) - 'C'.codeUnitAt(0)).abs() * 10 +
            (first.number + last.number - (StadiumSection.positionsPerRow + 1))
                .abs();
        if (bestScore == null || score < bestScore) {
          bestScore = score;
          best = row.sublist(start, start + count);
        }
      }
    }
    return best;
  }

  bool selectAvailableGroup(List<Seat> seats) {
    if (seats.isEmpty ||
        seats.any(
          (seat) =>
              stadium.byId[seat.id] != seat ||
              statusOf(seat) != SeatStatus.available,
        )) {
      return false;
    }
    _selectedIds.addAll(seats.map((seat) => seat.id));
    _focused = seats[seats.length ~/ 2];
    notifyListeners();
    return true;
  }

  void setSectionFilter(SectionType? type) =>
      setFilters(section: type, status: _statusFilter);

  void setStatusFilter(SeatStatus? status) =>
      setFilters(section: _sectionFilter, status: status);

  void setFilters({
    required SectionType? section,
    required SeatStatus? status,
  }) {
    if (_sectionFilter == section && _statusFilter == status) return;
    _sectionFilter = section;
    _statusFilter = status;
    _focused = null;
    notifyListeners();
  }

  void clearFilters() {
    _sectionFilter = null;
    _statusFilter = null;
    _focused = null;
    notifyListeners();
  }

  void activate(Seat seat) {
    switch (statusOf(seat)) {
      case SeatStatus.available:
        _selectedIds.add(seat.id);
      case SeatStatus.selected:
        _selectedIds.remove(seat.id);
      case SeatStatus.booked || SeatStatus.locked:
        break;
    }
    _focused = seat;
    notifyListeners();
  }

  void remove(Seat seat) {
    if (_selectedIds.remove(seat.id)) notifyListeners();
  }

  void focus(Seat? seat) {
    if (_focused == seat) return;
    _focused = seat;
    notifyListeners();
  }

  BookingReceipt? confirmBooking() {
    if (_selectedIds.isEmpty ||
        selected.any(
          (seat) =>
              seat.bookingStatus != BookingStatus.available ||
              _bookedIds.contains(seat.id),
        )) {
      return null;
    }
    final receipt = BookingReceipt(selectedCount, total);
    _bookedIds.addAll(_selectedIds);
    _selectedIds.clear();
    notifyListeners();
    return receipt;
  }

  String get restorationState => jsonEncode({
    'selected': _selectedIds.toList(),
    'booked': _bookedIds.toList(),
    'section': _sectionFilter?.name,
    'status': _statusFilter?.name,
    'focused': _focused?.id,
  });

  void restore(String snapshot) {
    if (snapshot.isEmpty) return;
    final data = jsonDecode(snapshot) as Map<String, dynamic>;
    Iterable<String> availableIds(String key) =>
        (data[key] as List<dynamic>? ?? const []).whereType<String>().where(
          (id) => stadium.byId[id]?.bookingStatus == BookingStatus.available,
        );

    _bookedIds
      ..clear()
      ..addAll(availableIds('booked'));
    _selectedIds
      ..clear()
      ..addAll(
        availableIds('selected').where((id) => !_bookedIds.contains(id)),
      );
    _sectionFilter = SectionType.values
        .where((value) => value.name == data['section'])
        .firstOrNull;
    _statusFilter = SeatStatus.values
        .where((value) => value.name == data['status'])
        .firstOrNull;
    _focused = stadium.byId[data['focused']];
    notifyListeners();
  }
}

class BookingReceipt {
  const BookingReceipt(this.count, this.total);

  final int count;
  final int total;
}
