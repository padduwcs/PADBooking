import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stadium_booking/main.dart';
import 'package:stadium_booking/stadium/domain/stadium.dart';
import 'package:stadium_booking/stadium/domain/stadium_geometry.dart';
import 'package:stadium_booking/stadium/presentation/booking_sheet.dart';
import 'package:stadium_booking/stadium/presentation/brand_header.dart';
import 'package:stadium_booking/stadium/presentation/stadium_canvas.dart';
import 'package:stadium_booking/stadium/presentation/stadium_filters.dart';
import 'package:stadium_booking/stadium/presentation/stadium_intro.dart';
import 'package:stadium_booking/stadium/presentation/stadium_screen.dart';
import 'package:stadium_booking/stadium/rendering/stadium_intro_painter.dart';

final surface = find.byKey(StadiumCanvas.surfaceKey);
final toggle = find.byKey(BookingSheet.toggleKey);

StadiumCanvas canvas(WidgetTester tester) =>
    tester.widget<StadiumCanvas>(find.byType(StadiumCanvas));
Finder booking(String id) => find.byKey(ValueKey('booking-$id'));
Finder remove(String id) => find.byKey(ValueKey('remove-$id'));

Future<void> launch(
  WidgetTester tester, [
  Size size = const Size(390, 820),
  Widget app = const StadiumBookingApp(showIntro: false),
]) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(app);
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
  testWidgets('brand and map tools share one header in both themes', (
    tester,
  ) async {
    await launch(tester);
    final lockup = find.byKey(BrandHeader.lockupKey);
    final toggleAppearance = find.byTooltip('Chuyển sang chế độ sáng');
    expect(toggleAppearance, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(StadiumFilters),
        matching: toggleAppearance,
      ),
      findsOneWidget,
    );
    expect(
      tester.getCenter(toggleAppearance).dy,
      closeTo(tester.getCenter(lockup).dy, 1),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('pick-section'))).dx,
      greaterThan(tester.getTopRight(lockup).dx),
    );
    expect(
      tester.getBottomRight(toggleAppearance).dy,
      lessThan(tester.getTopLeft(surface).dy),
    );
    expect(
      tester.getCenter(toggleAppearance).dy,
      closeTo(tester.getCenter(find.byKey(StadiumFilters.filterKey)).dy, 1),
    );
    expect(
      find.descendant(
        of: lockup,
        matching: find.text('Position Allocation & Digital Booking'),
      ),
      findsOneWidget,
    );
    final prefix = find.text('Sân vận động');
    final title = find.text('Trống Đồng');
    final venue = tester.widget<Text>(title);
    final prefixStyle = tester.widget<Text>(prefix).style!;
    expect(venue.style?.fontFamily, 'Cormorant Garamond');
    expect(venue.style?.fontStyle, FontStyle.italic);
    expect(prefixStyle.fontFamily, venue.style!.fontFamily);
    expect(prefixStyle.fontStyle, venue.style!.fontStyle);
    expect(venue.style!.fontSize!, greaterThan(prefixStyle.fontSize!));
    expect(
      tester.getBottomLeft(prefix).dy,
      lessThanOrEqualTo(tester.getTopLeft(title).dy),
    );
    expect(
      tester.getTopLeft(title).dy - tester.getBottomLeft(lockup).dy,
      greaterThan(32),
    );
    expect(
      tester.getBottomLeft(title).dy,
      lessThan(tester.getTopLeft(surface).dy),
    );

    final images = find.descendant(of: lockup, matching: find.byType(Image));
    Iterable<String> assets() => tester.widgetList<Image>(images).map((image) {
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
    expect(
      tester.getCenter(lockup).dy,
      closeTo(tester.getCenter(find.byTooltip('Chuyển sang chế độ tối')).dy, 1),
    );
  });

  testWidgets('the introduction can be reopened without losing the booking', (
    tester,
  ) async {
    await launch(tester, const Size(390, 820), const StadiumBookingApp());
    final enter = find.text('Chọn chỗ ngồi');
    expect(enter.hitTestable(), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(FilledButton, 'Chọn chỗ ngồi'),
        matching: find.byType(Icon),
      ),
      findsNothing,
    );
    expect(surface.hitTestable(), findsNothing);
    final artwork = find.byKey(StadiumIntro.artworkKey);
    final backdrop = find.byKey(StadiumIntro.backdropKey);
    final stage = find.byKey(StadiumIntro.interactionKey);
    final title = find.descendant(
      of: find.byKey(StadiumIntro.titleFlightKey),
      matching: find.text('Trống Đồng'),
    );
    final bookingTitle = find.descendant(
      of: find.byType(StadiumScreen),
      matching: find.text('Trống Đồng'),
    );
    void expectTitleAboveModel() {
      expect(
        tester.getBottomLeft(title).dy,
        lessThanOrEqualTo(tester.getTopLeft(stage).dy + .01),
      );
      expect(
        tester.getBottomLeft(stage).dy,
        lessThan(tester.getTopLeft(enter).dy),
      );
    }

    expectTitleAboveModel();
    expect(tester.getSize(title).height, isPositive);
    expect(find.textContaining('Kéo ngang để xoay'), findsNothing);
    expect(tester.getCenter(stage).dy / 820, closeTo(.52, .05));
    StadiumIntroPainter model() =>
        tester.widget<CustomPaint>(artwork).painter! as StadiumIntroPainter;
    expect(model().day, isFalse);
    expect(model().orbit, 1);
    expect(
      model().project(StadiumGeometry.middle, height: 100)!.dy,
      lessThan(model().project(StadiumGeometry.middle)!.dy - 12),
    );

    final beforeDrag = model().project(StadiumGeometry.pitch.topLeft)!;
    final backdropBounds = tester.getRect(backdrop);
    final startTurn = model().camera.turn;
    final startTilt = model().camera.tilt;
    expect(startTurn, closeTo(-.659275, .000001));
    expect(startTilt, closeTo(1.004838, .000001));
    await tester.drag(stage, const Offset(116, 0));
    await tester.pump();
    expect(model().camera.turn, lessThan(startTurn));
    expect(
      (model().project(StadiumGeometry.pitch.topLeft)! - beforeDrag).distance,
      greaterThan(20),
    );
    await tester.drag(stage, const Offset(0, -90));
    await tester.pump();
    final tiltAfterPullingUp = model().camera.tilt;
    expect(tiltAfterPullingUp, greaterThan(startTilt));
    expect(tester.getRect(backdrop), backdropBounds);
    await tester.drag(stage, const Offset(0, 54));
    await tester.pump();
    expect(model().camera.tilt, lessThan(tiltAfterPullingUp));
    final draggedTurn = model().camera.turn;
    final draggedTilt = model().camera.tilt;

    tester.view.physicalSize = const Size(568, 320);
    await tester.pumpAndSettle();
    expectTitleAboveModel();
    expect(enter.hitTestable(), findsOneWidget);
    final from = model().project(StadiumGeometry.pitch.topLeft)!;
    final titleStart = tester.getRect(title);
    final titleDestination = tester.getRect(bookingTitle);
    await tester.tap(enter);
    await tester.pump();
    expect(model().project(StadiumGeometry.pitch.topLeft), from);
    await tester.pump(const Duration(milliseconds: 450));
    expect(artwork, findsOneWidget);
    expect(model().orbit, allOf(greaterThan(0), lessThan(1)));
    final titleInFlight = tester.getRect(title);
    expect(
      titleInFlight.center.dx,
      inInclusiveRange(titleDestination.center.dx, titleStart.center.dx),
    );
    expect(titleInFlight.center.dx, lessThan(titleStart.center.dx - 5));
    expect(surface.hitTestable(), findsNothing);
    await tester.pump(const Duration(milliseconds: 440));
    expect(model().orbit, 0);
    expect(
      tester.getRect(title).center.dx,
      closeTo(titleDestination.center.dx, 6),
    );
    final bookingOrigin =
        tester.getTopLeft(surface) - tester.getTopLeft(artwork);
    for (final point in [
      StadiumGeometry.pitch.topLeft,
      StadiumGeometry.standLabelCenter(StadiumStand.d),
      StadiumGeometry.standLabelCenter(StadiumStand.c),
    ]) {
      final expected = bookingOrigin + canvas(tester).camera.toScreen(point);
      expect((model().project(point)! - expected).distance, lessThan(.001));
      expect(
        (model().project(point, height: 150)! - expected).distance,
        lessThan(.001),
      );
    }
    await tester.pumpAndSettle();
    expect(enter, findsNothing);
    expect(surface.hitTestable(), findsOneWidget);

    tester.view.physicalSize = const Size(390, 820);
    await tester.pumpAndSettle();
    await tapSeat(tester, 'V1-A06');
    await selectFilters(tester, section: 'VIP');
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    final map = canvas(tester);
    map.camera.rotateBy(.47);
    await tester.tap(find.byTooltip('Phóng to'));
    await tester.pumpAndSettle();
    final savedPose = map.camera.pose;
    final logo = find.byKey(BrandHeader.lockupKey);
    final flight = find.byKey(StadiumIntro.brandFlightKey);
    final tagline = find.text('Position Allocation & Digital Booking');
    final movingTagline = find.descendant(of: flight, matching: tagline);
    final bookingTagline = find.descendant(of: logo, matching: tagline);
    expect(
      find.descendant(of: flight, matching: find.byType(Image)),
      findsNothing,
    );
    await tester.tap(find.byTooltip('Chuyển sang chế độ sáng'));
    await tester.pumpAndSettle();
    await tester.tap(logo);
    await tester.pumpAndSettle();
    expect(enter.hitTestable(), findsOneWidget);
    expect(model().day, isTrue);
    expect(model().camera.turn, draggedTurn);
    expect(model().camera.tilt, draggedTilt);
    expect(surface.hitTestable(), findsNothing);
    final introTitleY = tester.getCenter(title).dy;
    final bookingTitleY = tester.getCenter(bookingTitle).dy;
    expect(introTitleY, greaterThan(bookingTitleY + 24));
    expect(
      find.descendant(of: flight, matching: find.byType(Image)),
      findsNWidgets(2),
    );
    final introBrand = tester.getRect(movingTagline);
    final targetBrand = tester.getRect(bookingTagline);
    expect(introBrand.width, greaterThan(targetBrand.width));
    await tester.tap(enter);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(
      tester.getCenter(title).dy,
      inInclusiveRange(bookingTitleY, introTitleY - 5),
    );
    expect(
      tester.getCenter(movingTagline).dy,
      inInclusiveRange(targetBrand.center.dy + 5, introBrand.center.dy - 5),
    );
    await tester.pump(const Duration(milliseconds: 530));
    expect(
      (tester.getCenter(movingTagline) - targetBrand.center).distance,
      lessThan(.1),
    );
    await tester.pumpAndSettle();
    expect(map.controller.selected.single.id, 'V1-A06');
    expect(map.controller.sectionFilter, SectionType.vip);
    expect(map.camera.pose.center, savedPose.center);
    expect(map.camera.zoom, savedPose.zoom);
    expect(map.camera.angle, savedPose.angle);
    expect(booking('V1-A06'), findsOneWidget);

    await tester.tap(logo);
    await tester.pumpAndSettle();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(enter, findsNothing);
    expect(booking('V1-A06'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.restartAndRestore();
    expect(enter.hitTestable(), findsOneWidget);
    expect(model().camera.turn, startTurn);
    expect(model().camera.tilt, startTilt);
  });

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
    expect(find.text('V2'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp(r'Khán đài C\. Khu V2\. Vuốt')),
      findsOneWidget,
    );
    final section = map.activeSection.value!;
    final label = StadiumGeometry.sectionLabelCenter(section);
    final viewport = Offset.zero & map.camera.viewport;
    final labelBefore = map.camera.toScreen(label);
    expect(viewport.contains(labelBefore), isTrue);
    map.camera.rotateBy(.31);
    await tester.pumpAndSettle();
    final labelAfter = map.camera.toScreen(label);
    expect((labelAfter - labelBefore).distance, greaterThan(8));
    expect(viewport.contains(labelAfter), isTrue);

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
    await launch(tester, const Size(412, 850));
    final legend = find.byType(StadiumLegend);
    expect(tester.getSize(surface).width, 412);
    final guide = find.text('Chạm A–D để chọn khán đài');
    expect(guide, findsOneWidget);
    final map = canvas(tester);
    final pitchCenter =
        tester.getTopLeft(surface) +
        map.camera.toScreen(StadiumGeometry.pitch.center);
    expect(pitchCenter.dy, closeTo(850 * .455, 20));
    expect(
      tester.getTopLeft(guide).dy,
      greaterThan(
        tester.getTopLeft(surface).dy +
            map.camera.toScreen(const Offset(360, 710)).dy,
      ),
    );
    final zoomIn = find.byTooltip('Phóng to');
    expect(
      tester.getCenter(zoomIn).dy,
      closeTo(tester.getCenter(legend).dy, .1),
    );
    expect(
      tester.getTopLeft(legend).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(surface).dy),
    );
    expect(
      tester.getTopLeft(toggle).dy,
      greaterThan(tester.getBottomLeft(zoomIn).dy),
    );
    for (final status in SeatStatus.values) {
      expect(find.text(status.label).hitTestable(), findsOneWidget);
    }
    for (final type in SectionType.values) {
      expect(
        find.descendant(of: legend, matching: find.text(type.label)),
        findsOneWidget,
      );
    }
    final legendEntries = find.descendant(
      of: legend,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SeatStatusMark ||
            widget is Text &&
                SeatStatus.values.any((status) => status.label == widget.data),
      ),
    );
    final entryBounds = [
      for (var i = 0; i < legendEntries.evaluate().length; i++)
        tester.getRect(legendEntries.at(i)),
    ].reduce((bounds, entry) => bounds.expandToInclude(entry));
    expect(entryBounds.center.dx, closeTo(tester.getCenter(legend).dx, .5));
    final available = tester.getCenter(find.text(SeatStatus.available.label));
    final selected = tester.getCenter(find.text(SeatStatus.selected.label));
    final booked = tester.getCenter(find.text(SeatStatus.booked.label));
    final locked = tester.getCenter(find.text(SeatStatus.locked.label));
    expect(selected.dy, closeTo(available.dy, .1));
    expect(locked.dy, closeTo(booked.dy, .1));
    expect(booked.dy, greaterThan(available.dy));
    final overviewBounds = tester.getRect(surface);
    await tester.tapAt(
      tester.getTopLeft(surface) +
          map.camera.toScreen(StadiumGeometry.standLabelCenter(StadiumStand.a)),
    );
    await tester.pumpAndSettle();
    expect(map.activeStand.value, StadiumStand.a);
    expect(guide, findsNothing);
    expect(find.text('Khán đài A'), findsNothing);
    expect(find.text('Hai tầng'), findsNothing);
    final closeUpBounds = tester.getRect(surface);
    expect(closeUpBounds.width, overviewBounds.width);
    expect(closeUpBounds.height, closeTo(overviewBounds.height, .001));
    expect(closeUpBounds.top - overviewBounds.top, greaterThan(20));
    final badge = StadiumGeometry.standLabelBounds(StadiumStand.a);
    final badgeTop =
        map.camera.toScreen(badge.center).dy -
        badge.height * map.camera.scale / 2;
    expect(badgeTop, greaterThan(12));
    await tester.tap(find.byTooltip('Đặt lại góc nhìn'));
    await tester.pumpAndSettle();
    expect(tester.getRect(surface), overviewBounds);
    expect(guide, findsOneWidget);
    expect(find.text('V1'), findsNothing);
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
      final initialViewport = tester.getRect(surface);
      await tapSeat(tester, 'V1-A01');
      await tapSeat(tester, 'S1-A01');
      expect(tester.getRect(surface), initialViewport);
      expect(find.text('2 vị trí đã chọn'), findsOneWidget);
      expect(find.text('1.800.000 đ'), findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(booking('V1-A01'), findsOneWidget);
      expect(booking('S1-A01'), findsOneWidget);
      await tester.tap(remove('V1-A01'));
      await tester.pumpAndSettle();
      expect(booking('V1-A01'), findsNothing);
      expect(find.text('600.000 đ'), findsOneWidget);
      expect(
        find.byTooltip('Xem góc nhìn từ ghế').hitTestable(),
        findsOneWidget,
      );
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
      expect(map.controller.matchingCount, 60);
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
      expect(map.controller.matchingCount, 240);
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
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('V1-B03'),
        ),
        findsOneWidget,
      );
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

  testWidgets('collapsed booking shows the full seat, count and total', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final fonts = FontLoader('Be Vietnam Pro');
      for (final weight in ['Regular', 'Bold']) {
        fonts.addFont(rootBundle.load('assets/fonts/BeVietnamPro-$weight.ttf'));
      }
      await fonts.load();
    });
    await launch(tester);
    final controller = canvas(tester).controller;
    final available = controller.stadium.seats.where(
      (seat) => controller.statusOf(seat) == SeatStatus.available,
    );
    final vip = available
        .where((seat) => seat.section.id == 'V2')
        .take(5)
        .toList();
    expect(
      controller.selectAvailableGroup([
        ...vip,
        available.firstWhere(
          (seat) => seat.section.type == SectionType.standard,
        ),
      ]),
      isTrue,
    );
    controller.focus(vip.first);
    await tester.pumpAndSettle();

    final seat = find.text(vip.first.id);
    final selection = find.text('6 vị trí đã chọn');
    final total = find.text('6.600.000 đ');
    void expectFullText() {
      for (final label in [seat, selection, total]) {
        expect(label, findsOneWidget);
        final rendered = tester.renderObject<RenderParagraph>(label);
        expect(rendered.didExceedMaxLines, isFalse);
        final area = tester.getRect(find.byType(BookingSheet));
        final text = tester.getRect(label);
        expect(area.contains(text.topLeft), isTrue);
        expect(area.contains(text.bottomRight), isTrue);
      }
    }

    expectFullText();
    expect(
      tester.getCenter(total).dy,
      closeTo(tester.getCenter(toggle).dy, .1),
    );
    expect(tester.getCenter(seat).dx, lessThan(tester.getTopLeft(toggle).dx));

    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expectFullText();
    expect(
      tester.getCenter(total).dy,
      greaterThan(tester.getCenter(selection).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
