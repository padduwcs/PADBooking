import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stadium_booking/main.dart';
import 'package:stadium_booking/stadium/domain/stadium.dart';
import 'package:stadium_booking/stadium/domain/stadium_geometry.dart';
import 'package:stadium_booking/stadium/presentation/booking_sheet.dart';
import 'package:stadium_booking/stadium/presentation/stadium_canvas.dart';
import 'package:stadium_booking/stadium/presentation/stadium_filters.dart';

final _surface = find.byKey(StadiumCanvas.surfaceKey);
final _toggle = find.byKey(BookingSheet.toggleKey);
const _recordDemo = bool.fromEnvironment('STADIUM_RECORD_DEMO');

StadiumCanvas _map(WidgetTester tester) =>
    tester.widget<StadiumCanvas>(find.byType(StadiumCanvas));

Finder _item(Seat seat) => find.byKey(ValueKey('booking-${seat.id}'));

Future<void> _orient(WidgetTester tester, DeviceOrientation target) async {
  await SystemChrome.setPreferredOrientations([target]);
  for (var attempt = 0; attempt < 40; attempt++) {
    await tester.pumpAndSettle();
    final size = tester.view.physicalSize;
    if ((size.width > size.height) ==
        (target == DeviceOrientation.landscapeLeft)) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('Android did not change its display orientation to $target');
}

Future<void> _chapter(String name, [int seconds = 5]) async {
  if (_recordDemo) {
    debugPrint('STADIUM_DEMO $name ${DateTime.now().millisecondsSinceEpoch}');
    await Future<void>.delayed(Duration(seconds: seconds));
  }
}

Future<void> _tapWorld(WidgetTester tester, Offset world) async {
  final camera = _map(tester).camera;
  final local = camera.toScreen(world);
  expect((Offset.zero & camera.viewport).contains(local), isTrue);
  await tester.tapAt(tester.getTopLeft(_surface) + local);
  await tester.pumpAndSettle();
}

Seat _visibleAvailable(WidgetTester tester, {Seat? except}) {
  final map = _map(tester);
  final visible = (Offset.zero & map.camera.viewport).deflate(16);
  return map.controller.stadium.seats.firstWhere(
    (seat) =>
        seat != except &&
        map.controller.statusOf(seat) == SeatStatus.available &&
        visible.contains(map.camera.toScreen(seat.worldCenter)),
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('two-pointer zoom, pan, booking and Android rotation', (
    tester,
  ) async {
    addTearDown(() => SystemChrome.setPreferredOrientations([]));
    await tester.pumpWidget(const StadiumBookingApp());
    await _orient(tester, DeviceOrientation.portraitUp);
    await _chapter('intro', 5);
    await tester.tap(find.text('Chọn chỗ ngồi'));
    await tester.pumpAndSettle();
    await _chapter('overview', 5);
    final map = _map(tester);
    final controller = map.controller;
    final camera = map.camera;
    await _tapWorld(tester, StadiumGeometry.standLabelCenter(StadiumStand.a));
    expect(camera.zoom, greaterThan(1.6));
    expect(map.activeStand.value, StadiumStand.a);
    expect(controller.selectedCount, 0);
    final viewport = Offset.zero & camera.viewport;
    for (final seat in controller.stadium.seats.where(
      (seat) => seat.section.stand == StadiumStand.a,
    )) {
      expect(
        viewport.contains(camera.toScreen(seat.worldCenter)),
        isTrue,
        reason: seat.id,
      );
    }
    await _chapter('section-focus');

    final origin = tester.getTopLeft(_surface);
    final focal = camera.viewportCenter + const Offset(-27, 23);
    final initial = camera.zoom;
    final first = await tester.startGesture(
      origin + focal - const Offset(30, 0),
    );
    final second = await tester.startGesture(
      origin + focal + const Offset(30, 0),
    );
    Future<void> spread(Offset center, double halfSpan) async {
      await first.moveTo(origin + center - Offset(halfSpan, 0));
      await second.moveTo(origin + center + Offset(halfSpan, 0));
      await tester.pump(Duration(milliseconds: _recordDemo ? 120 : 16));
    }

    for (var step = 1; step <= 6; step++) {
      await spread(focal, 30 + 4 * step.toDouble());
    }
    expect(camera.zoom, greaterThan(initial));
    final zoomAtAnchor = camera.zoom;
    final anchor = camera.toWorld(focal);
    for (var step = 1; step <= 8; step++) {
      final fraction = step / 8;
      await spread(focal + const Offset(12, 9) * fraction, 54 + 19 * fraction);
    }
    expect(
      (camera.toScreen(anchor) - focal - const Offset(12, 9)).distance,
      lessThan(1.25),
    );
    expect(camera.zoom, closeTo(zoomAtAnchor * 73 / 54, .05));
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    expect(controller.selectedCount, 0);
    await _chapter('pinch');

    final firstSeat = _visibleAvailable(tester);
    await _tapWorld(tester, firstSeat.worldCenter);
    expect(controller.selected.single, firstSeat);
    await _chapter('select');
    await _tapWorld(tester, firstSeat.worldCenter);
    expect(controller.selectedCount, 0);
    await _chapter('deselect', 3);
    await _tapWorld(tester, firstSeat.worldCenter);

    final beforePan = camera.offset;
    final pan = await tester.startGesture(tester.getCenter(_surface));
    for (var step = 0; step < 9; step++) {
      await pan.moveBy(const Offset(11, -8));
      await tester.pump(Duration(milliseconds: _recordDemo ? 100 : 16));
    }
    await pan.up();
    await tester.pumpAndSettle();
    expect((camera.offset - beforePan).distance, greaterThan(45));
    expect(controller.selected.single, firstSeat);
    await _chapter('pan');

    final secondSeat = _visibleAvailable(tester, except: firstSeat);
    await _tapWorld(tester, secondSeat.worldCenter);
    expect(controller.selected, [firstSeat, secondSeat]);
    await tester.tap(_toggle);
    await tester.pumpAndSettle();
    expect(_item(firstSeat), findsOneWidget);
    expect(_item(secondSeat), findsOneWidget);
    await _chapter('booking-open');

    await tester.tap(find.byKey(ValueKey('remove-${secondSeat.id}')));
    await tester.pumpAndSettle();
    expect(controller.statusOf(secondSeat), SeatStatus.available);
    expect(controller.selected.single, firstSeat);
    await _chapter('booking-remove', 4);

    await tester.tap(find.byKey(StadiumFilters.filterKey));
    await tester.pumpAndSettle();
    expect(find.text('Loại khu'), findsOneWidget);
    expect(find.text('Trạng thái'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Standing'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Đang chọn'));
    await tester.pumpAndSettle();
    expect(controller.sectionFilter, isNull);
    expect(controller.statusFilter, isNull);
    await _chapter('filter-options', 3);
    await tester.tap(find.byKey(StadiumFilters.applyKey));
    await tester.pumpAndSettle();
    expect(controller.sectionFilter, SectionType.standing);
    expect(controller.selected.single, firstSeat);
    expect(find.text('Không có vị trí phù hợp'), findsOneWidget);
    await _chapter('filter', 6);

    await tester.tap(_item(firstSeat));
    await tester.pumpAndSettle();
    expect(controller.focused, firstSeat);
    expect(camera.zoom, closeTo(4.7, .001));
    await _chapter('booking-focus', 4);
    await tester.tap(find.byTooltip('Đặt lại góc nhìn'));
    await tester.pumpAndSettle();
    expect(camera.zoom, closeTo(1, .001));
    expect(controller.sectionFilter, SectionType.standing);
    expect(controller.statusFilter, SeatStatus.selected);
    expect(controller.selected.single, firstSeat);
    await _chapter('reset', 5);

    await _orient(tester, DeviceOrientation.landscapeLeft);
    expect(_item(firstSeat), findsOneWidget);
    expect(controller.selected.single, firstSeat);
    expect(tester.getSize(_surface).height, greaterThan(140));
    expect(
      tester.getRect(find.byKey(BookingSheet.confirmKey)).bottom,
      lessThan(tester.getRect(find.byType(BookingSheet)).bottom),
    );
    expect(tester.takeException(), isNull);
    await _chapter('landscape', 7);
    await _orient(tester, DeviceOrientation.portraitUp);
    expect(_item(firstSeat), findsOneWidget);
    expect(controller.selected.single, firstSeat);
    expect(tester.takeException(), isNull);
    await _chapter('portrait', 4);

    await tester.tap(find.byKey(BookingSheet.confirmKey));
    await tester.pumpAndSettle();
    expect(find.text('Đặt vé thành công'), findsOneWidget);
    expect(controller.statusOf(firstSeat), SeatStatus.booked);
    expect(controller.selectedCount, 0);
    await _chapter('mock-confirm', 6);
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa lọc'));
    await tester.pumpAndSettle();
    await _tapWorld(tester, firstSeat.worldCenter);
    expect(controller.selectedCount, 0);
    expect(controller.focused, firstSeat);
    expect(controller.statusOf(firstSeat), SeatStatus.booked);
    await _chapter('booked-recheck', 4);

    await tester.tap(find.byKey(const Key('pick-section')));
    await tester.pumpAndSettle();
    await _chapter('section-list', 4);
    final lowerC = find.byKey(const ValueKey('quick-section-V2'));
    await tester.ensureVisible(lowerC);
    await tester.tap(lowerC);
    await tester.pumpAndSettle();
    expect(camera.zoom, greaterThan(1.7));
    expect(map.activeStand.value, StadiumStand.c);
    expect(camera.pose.center.dy, greaterThan(StadiumGeometry.middle.dy));
    await _chapter('section-jump', 4);

    await tester.tap(find.byKey(const Key('find-adjacent')));
    await tester.pumpAndSettle();
    expect(find.text('Tìm vị trí liền nhau'), findsOneWidget);
    expect(controller.selectedCount, 0);
    await _chapter('adjacent-search', 5);
    await tester.tap(find.byKey(const Key('accept-adjacent-seats')));
    await tester.pumpAndSettle();
    final group = controller.selected.toList();
    expect(group, hasLength(2));
    expect(group.first.section, group.last.section);
    expect(group.first.row, group.last.row);
    expect(group.last.number - group.first.number, 1);
    expect(camera.zoom, closeTo(4.1, .001));
    await _chapter('adjacent-selected', 5);
    await tester.tap(find.byKey(const Key('seat-details')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem góc nhìn'));
    await tester.pumpAndSettle();
    expect(find.text('Góc nhìn từ ghế'), findsOneWidget);
    expect(find.text(controller.focused!.id), findsWidgets);
    expect(find.byTooltip('Nhìn về giữa sân'), findsOneWidget);
    await _chapter('seat-preview', 6);
    final panorama = find.byKey(const Key('seat-panorama'));
    await tester.ensureVisible(panorama);
    await tester.drag(panorama, const Offset(230, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _chapter('seat-preview-pan', 4);

    Navigator.of(tester.element(panorama)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Đặt lại góc nhìn'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Chuyển sang chế độ sáng'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Chuyển sang chế độ tối'), findsOneWidget);
    expect(controller.selected, group);
    await _chapter('day', 5);

    final pivot =
        tester.getTopLeft(_surface) + camera.toScreen(StadiumGeometry.middle);
    const radius = 102.0;
    final orbit = await tester.startGesture(pivot + const Offset(0, -radius));
    var turned = 0.0;
    var previousAngle = camera.angle;
    for (var step = 1; step <= 48; step++) {
      final direction = -math.pi / 2 + step * .156;
      await orbit.moveTo(pivot + Offset.fromDirection(direction, radius));
      await tester.pump(Duration(milliseconds: _recordDemo ? 48 : 12));
      final change = camera.angle - previousAngle;
      turned += math.atan2(math.sin(change), math.cos(change));
      previousAngle = camera.angle;
    }
    await orbit.up();
    await tester.pumpAndSettle();
    final angle = camera.angle;
    expect(turned, greaterThan(2 * math.pi));
    expect(angle, greaterThan(.5));
    await _chapter('rotate-stadium', 5);
    await _tapWorld(tester, group.first.worldCenter);
    expect(controller.selected, [group.last]);
    expect(camera.angle, angle);
    await _orient(tester, DeviceOrientation.landscapeLeft);
    expect(camera.angle, angle);
    expect(controller.selected, [group.last]);
    await _chapter('rotate-landscape', 4);
    await tester.tap(find.byTooltip('Đặt lại góc nhìn'));
    await tester.pumpAndSettle();
    expect(camera.angle, 0);
    expect(controller.selected, [group.last]);
    await _orient(tester, DeviceOrientation.portraitUp);
    final moreTickets = controller.stadium.seats
        .where((seat) => controller.statusOf(seat) == SeatStatus.available)
        .take(14)
        .toList();
    expect(controller.selectAvailableGroup(moreTickets), isTrue);
    await tester.pumpAndSettle();
    await tester.tap(_toggle);
    await tester.pumpAndSettle();
    final list = find.byKey(BookingSheet.listKey);
    final listScroll = find.descendant(
      of: list,
      matching: find.byType(Scrollable),
    );
    expect(tester.widget<ListView>(list).controller!.offset, 0);
    await tester.drag(list, const Offset(0, -160));
    await tester.pumpAndSettle();
    expect(tester.widget<ListView>(list).controller!.offset, greaterThan(0));
    await tester.scrollUntilVisible(
      _item(moreTickets.last),
      150,
      scrollable: listScroll,
    );
    expect(_item(moreTickets.last).hitTestable(), findsOneWidget);
    expect(find.byKey(BookingSheet.confirmKey).hitTestable(), findsOneWidget);
    await _chapter('booking-scroll', 4);
    await _chapter('end', 1);
  });
}
