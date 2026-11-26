import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stadium_booking/main.dart';
import 'package:stadium_booking/stadium/domain/stadium.dart';
import 'package:stadium_booking/stadium/domain/stadium_geometry.dart';
import 'package:stadium_booking/stadium/presentation/booking_sheet.dart';
import 'package:stadium_booking/stadium/presentation/brand_header.dart';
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

Future<void> selectFilters(
  WidgetTester tester, {
  String? section,
  String? status,
}) async {
  await tester.tap(find.byKey(StadiumFilters.filterKey));
  await tester.pumpAndSettle();
  for (final value in [?section, ?status]) {
    final choice = find.widgetWithText(ChoiceChip, value);
    await tester.ensureVisible(choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(StadiumFilters.applyKey));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'brand uses its original colors and the appearance switch lines up with the tools',
    (tester) async {
      await launch(tester);
      final lockup = find.byKey(BrandHeader.lockupKey);
      final toggleAppearance = find.byTooltip('Chuyển sang chế độ sáng');
      expect(tester.getCenter(lockup).dx, closeTo(195, .1));
      expect(toggleAppearance, findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(StadiumFilters),
          matching: toggleAppearance,
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(toggleAppearance).dy,
        greaterThan(tester.getBottomLeft(lockup).dy),
      );
      expect(
        tester.getBottomRight(toggleAppearance).dy,
        lessThan(tester.getTopLeft(surface).dy),
      );
      expect(
        tester.getCenter(toggleAppearance).dy,
        closeTo(tester.getCenter(find.byKey(StadiumFilters.filterKey)).dy, 1),
      );
      expect(find.text('Sân vận động Trống Đồng'), findsOneWidget);
      expect(
        find.text('Position Allocation & Digital Booking'),
        findsOneWidget,
      );

      final images = find.descendant(of: lockup, matching: find.byType(Image));
      Iterable<String> assets() =>
          tester.widgetList<Image>(images).map((image) {
            expect(image.color, isNull);
            return (image.image as AssetImage).assetName;
          });
      expect(assets(), [
        'assets/branding/emblem.png',
        'assets/branding/wordmark.png',
      ]);
      await tester.tap(toggleAppearance);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Chuyển sang chế độ tối'), findsOneWidget);
      expect(assets(), [
        'assets/branding/emblem.png',
        'assets/branding/wordmark.png',
      ]);
      expect(tester.getCenter(lockup).dx, closeTo(195, .1));
    },
  );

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

    await selectFilters(tester, section: 'VIP');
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
    final legend = find.byType(StadiumLegend);
    expect(
      tester.getTopLeft(legend).dy,
      closeTo(tester.getBottomLeft(surface).dy, .1),
    );
    expect(
      tester.getCenter(legend).dx,
      closeTo(tester.getCenter(surface).dx, .1),
    );
    final title = find.text('Sân vận động Trống Đồng');
    expect(tester.widget<Text>(title).style?.fontFamily, 'Lora');
    expect(
      tester.getCenter(title).dx,
      closeTo(tester.getCenter(surface).dx, .1),
    );
    final zoomIn = find.byTooltip('Phóng to');
    expect(
      tester.getCenter(zoomIn).dx,
      closeTo(tester.getCenter(surface).dx, .1),
    );
    expect(
      tester.getTopLeft(zoomIn).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(legend).dy),
    );
    expect(
      tester.getTopLeft(toggle).dy,
      greaterThan(tester.getBottomLeft(zoomIn).dy),
    );
    expect(find.text('Vuốt quanh sân để xoay'), findsNothing);
    expect(find.text('Hà Nội · 200 vị trí'), findsNothing);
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
    'filter choices survive a rotation while the filter sheet is open',
    (tester) async {
      await launch(tester);
      final controller = canvas(tester).controller;
      await tester.tap(find.byKey(StadiumFilters.filterKey));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'VIP'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Còn trống'));
      await tester.pumpAndSettle();
      expect(controller.hasFilter, isFalse);
      tester.view.physicalSize = const Size(640, 360);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(StadiumFilters.applyKey));
      await tester.pumpAndSettle();
      expect(controller.sectionFilter, SectionType.vip);
      expect(controller.statusFilter, SeatStatus.available);
      expect(tester.takeException(), isNull);
    },
  );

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
      await selectFilters(tester, section: 'Standing');
      expect(map.controller.sectionFilter, SectionType.standing);
      expect(map.controller.matchingCount, 50);
      await tapSeat(tester, 'V1-A02');
      expect(map.controller.selectedCount, 1);
      await selectFilters(tester, status: 'Đang chọn');
      expect(find.text('Không có vị trí phù hợp'), findsOneWidget);
      expect(map.controller.selectedCount, 1);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.tap(booking('V1-A01'));
      await tester.pumpAndSettle();
      expect(find.text('Vị trí ngoài bộ lọc'), findsOneWidget);
      expect(
        find.text('V1-A01 · 0 kết quả · Standing · Đang chọn'),
        findsOneWidget,
      );
      expect(find.text('Không có vị trí phù hợp'), findsNothing);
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
      await selectFilters(tester, section: 'VIP');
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
      for (final orientation in [
        const Size(640, 320),
        const Size(568, 320),
        const Size(320, 568),
      ]) {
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

  testWidgets('booking stays usable with large text on a compact screen', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await launch(tester, const Size(320, 568));
    await tapSeat(tester, 'V1-A01');
    expect(canvas(tester).controller.selectedCount, 1);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(booking('V1-A01'), findsOneWidget);
    expect(tester.getSize(surface).height, greaterThan(80));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Xem góc nhìn từ ghế'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('seat-panorama')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Đóng góc nhìn'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(568, 320);
    await tester.pumpAndSettle();
    expect(booking('V1-A01'), findsOneWidget);
    expect(tester.getSize(surface).height, greaterThan(85));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Flutter restoration recovers selection, filter and sheet expansion',
    (tester) async {
      await launch(tester);
      await tapSeat(tester, 'V1-A01');
      await selectFilters(tester, section: 'VIP');
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.restartAndRestore();
      expect(booking('V1-A01'), findsOneWidget);
      expect(canvas(tester).controller.sectionFilter, SectionType.vip);
      expect(canvas(tester).controller.selectedCount, 1);
    },
  );

  testWidgets(
    'appearance and rotation keep the current booking and map controls usable',
    (tester) async {
      await launch(tester);
      final map = canvas(tester);
      await tapSeat(tester, 'V1-A01');
      await selectFilters(tester, section: 'VIP');
      await tester.drag(surface, const Offset(100, 0));
      await tester.pumpAndSettle();
      final angle = map.camera.angle;
      expect(angle, greaterThan(.5));
      await tester.tap(find.byTooltip('Chuyển sang chế độ sáng'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Chuyển sang chế độ tối'), findsOneWidget);
      expect(map.camera.angle, angle);
      expect(map.controller.selected.single.id, 'V1-A01');
      await tapSeat(tester, 'V1-A02');
      expect(map.controller.selectedCount, 2);
      tester.view.physicalSize = const Size(568, 320);
      await tester.pumpAndSettle();
      expect(map.camera.angle, angle);
      await tester.tap(find.byTooltip('Đặt lại góc nhìn'));
      await tester.pumpAndSettle();
      expect(map.camera.angle, 0);
      expect(map.controller.selectedCount, 2);
      expect(map.controller.sectionFilter, SectionType.vip);
      await tester.restartAndRestore();
      expect(find.byTooltip('Chuyển sang chế độ tối'), findsOneWidget);
      expect(canvas(tester).controller.selectedCount, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'one continuous orbit makes a full turn without jumping the map',
    (tester) async {
      await launch(tester);
      final camera = canvas(tester).camera;
      final origin = tester.getTopLeft(surface);
      final center = origin + camera.toScreen(StadiumGeometry.middle);
      final finger = await tester.startGesture(center + const Offset(0, -104));
      var oldAngle = camera.angle;
      var total = 0.0;
      for (var step = 1; step <= 80; step++) {
        final angle = -math.pi / 2 + step * math.pi / 32;
        await finger.moveTo(center + Offset.fromDirection(angle, 104));
        await tester.pump();
        final change = camera.angle - oldAngle;
        final delta = math.atan2(math.sin(change), math.cos(change));
        expect(delta, inInclusiveRange(-1e-6, .21));
        total += delta;
        oldAngle = camera.angle;
      }
      await finger.up();
      expect(total, greaterThan(math.pi * 2));
      expect(
        (origin + camera.toScreen(StadiumGeometry.middle) - center).distance,
        lessThan(.25),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'twisting two fingers rotates an already zoomed map and keeps the zoom',
    (tester) async {
      await launch(tester);
      await tester.tap(find.byTooltip('Phóng to'));
      await tester.pumpAndSettle();
      final camera = canvas(tester).camera;
      final zoom = camera.zoom;
      final center = tester.getCenter(surface);
      final left = await tester.startGesture(center - const Offset(56, 0));
      final right = await tester.startGesture(center + const Offset(56, 0));
      for (var step = 1; step <= 22; step++) {
        final vector = Offset.fromDirection(step / 22 * 1.25, 56);
        await left.moveTo(center - vector);
        await right.moveTo(center + vector);
        await tester.pump();
      }
      await left.up();
      await right.up();
      expect(camera.angle, greaterThan(.65));
      expect(camera.zoom, closeTo(zoom, .15));
      expect(tester.takeException(), isNull);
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
    final list = find.byKey(BookingSheet.listKey);
    final scroll = tester.widget<ListView>(list).controller!;
    expect(scroll.offset, 0);
    await tester.drag(list, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    expect(find.byKey(BookingSheet.confirmKey).hitTestable(), findsOneWidget);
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
      expect(find.text('Góc nhìn từ ghế'), findsOneWidget);
      expect(find.text('V1-B03'), findsOneWidget);
      expect(find.byKey(const Key('seat-panorama')), findsOneWidget);
      expect(find.text('Kéo ngang để đổi hướng nhìn'), findsNothing);
      expect(find.text('Chọn vị trí'), findsNothing);
      await tester.tap(find.byTooltip('Quay lại chi tiết ghế'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Hàng B · Ghế 03'), findsOneWidget);

      Navigator.of(tester.element(find.text('Xem góc nhìn'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xem góc nhìn từ ghế'));
      await tester.pumpAndSettle();
      expect(find.text('Góc nhìn từ ghế'), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng góc nhìn'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('seat-panorama')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
