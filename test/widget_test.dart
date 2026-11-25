import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stadium_booking/main.dart';
import 'package:stadium_booking/stadium/domain/stadium.dart';
import 'package:stadium_booking/stadium/domain/stadium_geometry.dart';
import 'package:stadium_booking/stadium/presentation/booking_sheet.dart';
import 'package:stadium_booking/stadium/presentation/stadium_canvas.dart';
import 'package:stadium_booking/stadium/presentation/stadium_filters.dart';

final surface = find.byKey(StadiumCanvas.surfaceKey);
final toggle = find.byKey(BookingSheet.toggleKey);

StadiumCanvas canvas(WidgetTester tester) =>
    tester.widget<StadiumCanvas>(find.byType(StadiumCanvas));
Finder booking(String id) => find.byKey(ValueKey('booking-$id'));
Finder remove(String id) => find.byKey(ValueKey('remove-$id'));

Future<void> launch(
  WidgetTester tester, [
  Size size = const Size(390, 820),
]) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const StadiumBookingApp());
  await tester.pumpAndSettle();
}

Future<void> tapSeat(WidgetTester tester, String id) async {
  final map = canvas(tester);
  await tester.tapAt(
    tester.getTopLeft(surface) +
        map.camera.toScreen(map.controller.stadium.byId[id]!.worldCenter),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('quick actions fly to a section and select a suggested group', (
    tester,
  ) async {
    await launch(tester);
    final map = canvas(tester);
    await tester.tap(find.byKey(const Key('pick-section')));
    await tester.pumpAndSettle();
    expect(find.text('Chọn khán đài'), findsOneWidget);
    final lowerC = find.byKey(const ValueKey('quick-section-V2'));
    await tester.ensureVisible(lowerC);
    await tester.tap(lowerC);
    await tester.pumpAndSettle();
    expect(map.camera.zoom, greaterThan(1.7));
    expect(map.activeStand.value, StadiumStand.c);
    expect(map.camera.pose.center.dy, greaterThan(StadiumGeometry.middle.dy));

    await tester.tap(find.widgetWithText(ChoiceChip, 'VIP'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('find-adjacent')));
    await tester.pumpAndSettle();
    expect(find.text('Tìm vị trí liền nhau'), findsOneWidget);
    expect(map.controller.selectedCount, 0);
    await tester.tap(find.byKey(const Key('accept-adjacent-seats')));
    await tester.pumpAndSettle();
    expect(map.camera.zoom, closeTo(4.1, .001));
    expect(map.controller.selectedCount, 2);
    expect(map.controller.sectionFilter, SectionType.vip);
    expect(map.controller.total, 2400000);
    expect(find.text('2 vị trí đã chọn'), findsOneWidget);
  });

  testWidgets('shows legend, controls and a usable empty booking list', (
    tester,
  ) async {
    await launch(tester);
    for (final status in SeatStatus.values) {
      expect(find.text(status.label), findsOneWidget);
    }
    expect(find.text('0 vị trí đã chọn'), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.textContaining('Chưa có vị trí nào'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(BookingSheet.confirmKey))
          .onPressed,
      isNull,
    );
    expect(tester.getSize(surface).height, greaterThan(150));
  });

  testWidgets(
    'canvas and booking list update each other, with focus and mock confirmation',
    (tester) async {
      await launch(tester);
      final controller = canvas(tester).controller;
      await tapSeat(tester, 'V1-A01');
      await tapSeat(tester, 'S1-A01');
      expect(find.text('2 vị trí đã chọn'), findsOneWidget);
      expect(find.text('1.800.000 đ'), findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(booking('V1-A01'), findsOneWidget);
      expect(booking('S1-A01'), findsOneWidget);
      await tester.tap(remove('V1-A01'));
      await tester.pumpAndSettle();
      expect(booking('V1-A01'), findsNothing);
      expect(
        controller.statusOf(controller.stadium.byId['V1-A01']!),
        SeatStatus.available,
      );
      await tester.tap(booking('S1-A01'));
      await tester.pumpAndSettle();
      expect(canvas(tester).camera.zoom, closeTo(4.7, .001));
      expect(controller.focused?.id, 'S1-A01');
      await tester.tap(find.byKey(BookingSheet.confirmKey));
      await tester.pumpAndSettle();
      expect(find.text('Đặt vé thành công'), findsOneWidget);
      expect(
        controller.statusOf(controller.stadium.byId['S1-A01']!),
        SeatStatus.booked,
      );
      expect(controller.selected, isEmpty);
    },
  );

  testWidgets(
    'area and status filters retain hidden selection and can be cleared',
    (tester) async {
      await launch(tester);
      final map = canvas(tester);
      await tapSeat(tester, 'V1-A01');
      final standing = find.widgetWithText(ChoiceChip, 'Standing');
      await tester.ensureVisible(standing);
      await tester.pumpAndSettle();
      await tester.tap(standing);
      await tester.pumpAndSettle();
      expect(map.controller.sectionFilter, SectionType.standing);
      expect(map.controller.matchingCount, 50);
      await tapSeat(tester, 'V1-A02');
      expect(map.controller.selectedCount, 1);
      await tester.tap(find.byKey(StadiumFilters.statusKey));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PopupMenuItem<String>, 'Đang chọn'));
      await tester.pumpAndSettle();
      expect(find.text('Không có vị trí phù hợp'), findsOneWidget);
      expect(map.controller.selectedCount, 1);
      await tester.tap(find.text('Xóa lọc'));
      await tester.pumpAndSettle();
      expect(map.controller.matchingCount, 200);
      expect(map.controller.selectedCount, 1);
    },
  );

  testWidgets(
    'controls, section animation and reset preserve filter and selection',
    (tester) async {
      await launch(tester);
      final map = canvas(tester);
      await tapSeat(tester, 'V1-A01');
      await tester.tap(find.widgetWithText(ChoiceChip, 'VIP'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Phóng to'));
      await tester.pumpAndSettle();
      expect(map.camera.zoom, closeTo(1.45, 1e-9));
      await tester.tap(find.byTooltip('Thu nhỏ'));
      await tester.pumpAndSettle();
      final label = StadiumGeometry.standLabelCenter(StadiumStand.a);
      await tester.tapAt(
        tester.getTopLeft(surface) + map.camera.toScreen(label),
      );
      await tester.pumpAndSettle();
      expect(map.camera.zoom, greaterThan(1.7));
      expect(map.activeStand.value, StadiumStand.a);
      await tester.tap(find.byTooltip('Đặt lại góc nhìn'));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 100));
      expect(map.camera.zoom, greaterThan(1));
      await tester.pumpAndSettle();
      expect(map.camera.zoom, closeTo(1, 1e-9));
      expect(map.activeStand.value, isNull);
      expect(map.controller.sectionFilter, SectionType.vip);
      expect(map.controller.selectedCount, 1);
    },
  );

  testWidgets(
    'a seat selected under the available filter can be deselected on the map',
    (tester) async {
      await launch(tester);
      final controller = canvas(tester).controller;
      controller.setStatusFilter(SeatStatus.available);
      await tester.pumpAndSettle();
      await tapSeat(tester, 'V1-A01');
      await tapSeat(tester, 'V1-A02');
      await tapSeat(tester, 'V1-A01');
      expect(controller.selected.single.id, 'V1-A02');
      expect(controller.statusFilter, SeatStatus.available);
    },
  );

  testWidgets(
    'compact portrait and landscape keep open sheet, camera and selected item',
    (tester) async {
      await launch(tester, const Size(320, 568));
      await tapSeat(tester, 'V1-A01');
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.tap(booking('V1-A01'));
      await tester.pumpAndSettle();
      for (final orientation in [const Size(640, 320), const Size(320, 568)]) {
        tester.view.physicalSize = orientation;
        await tester.pumpAndSettle();
        expect(booking('V1-A01'), findsOneWidget);
        expect(canvas(tester).camera.zoom, closeTo(4.7, .001));
        expect(
          tester.getSize(surface).height,
          greaterThan(85),
          reason: '$orientation',
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Flutter restoration recovers selection, filter and sheet expansion',
    (tester) async {
      await launch(tester);
      await tapSeat(tester, 'V1-A01');
      await tester.tap(find.widgetWithText(ChoiceChip, 'VIP'));
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.restartAndRestore();
      expect(booking('V1-A01'), findsOneWidget);
      expect(canvas(tester).controller.sectionFilter, SectionType.vip);
      expect(canvas(tester).controller.selectedCount, 1);
    },
  );

  testWidgets('booking list scrolls with many independent selections', (
    tester,
  ) async {
    await launch(tester);
    final controller = canvas(tester).controller;
    final chosen = controller.stadium.seats
        .where((seat) => seat.bookingStatus == BookingStatus.available)
        .take(45)
        .toList();
    for (final seat in chosen) {
      controller.activate(seat);
    }
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('45 vị trí đã chọn'), findsOneWidget);
    await tester.scrollUntilVisible(
      booking(chosen.last.id),
      275,
      scrollable: find.descendant(
        of: find.byType(BookingSheet),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(remove(chosen.last.id));
    await tester.pumpAndSettle();
    expect(controller.selectedCount, 44);
    expect(find.byKey(BookingSheet.confirmKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'seat details let users toggle directly and inspect locked seats',
    (tester) async {
      await launch(tester);
      await tapSeat(tester, 'V1-A01');
      await tester.tap(find.byKey(const Key('seat-details')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Hàng A · Ghế 01'), findsOneWidget);
      await tester.tap(find.text('Bỏ chọn vị trí'));
      await tester.pumpAndSettle();
      expect(canvas(tester).controller.selectedCount, 0);
      expect(find.text('Chọn vị trí'), findsOneWidget);
      Navigator.of(tester.element(find.text('Chọn vị trí'))).pop();
      await tester.pumpAndSettle();
      await tapSeat(tester, 'V1-B03');
      await tester.tap(find.byKey(const Key('seat-details')));
      await tester.pumpAndSettle();
      expect(find.text('Bị khóa'), findsWidgets);
      expect(find.text('Chọn vị trí'), findsNothing);
      await tester.tap(find.text('Xem góc nhìn'));
      await tester.pumpAndSettle();
      expect(find.text('Góc nhìn mô phỏng'), findsOneWidget);
      expect(find.text('VIP · V1-B03'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
