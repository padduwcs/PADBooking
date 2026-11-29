import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stadium_booking/main.dart';
import 'package:stadium_booking/stadium/presentation/stadium_canvas.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets(
    'samples UI and raster timing while zooming or turning the stadium and preview',
    (tester) async {
      await tester.pumpWidget(const StadiumBookingApp(showIntro: false));
      await tester.pumpAndSettle();
      final surface = find.byKey(StadiumCanvas.surfaceKey);
      final middle = tester.getCenter(surface);
      await tester.tap(find.byTooltip('Phóng to'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Phóng to'));
      await tester.pumpAndSettle();

      final scheduler = SchedulerBinding.instance;
      Future<Map<String, Object>> sample(
        Future<void> Function() perform,
      ) async {
        final samples = <FrameTiming>[];
        void record(List<FrameTiming> frames) => samples.addAll(frames);
        scheduler.addTimingsCallback(record);
        try {
          await perform();
          await tester.pumpAndSettle();
          // The profile engine batches timing callbacks.
          await Future<void>.delayed(const Duration(milliseconds: 1150));
        } finally {
          scheduler.removeTimingsCallback(record);
        }
        expect(samples.length, greaterThan(30));
        final uiMillis =
            samples
                .map((frame) => frame.buildDuration.inMicroseconds / 1000)
                .toList()
              ..sort();
        final rasterMillis =
            samples
                .map((frame) => frame.rasterDuration.inMicroseconds / 1000)
                .toList()
              ..sort();
        double p95(List<double> sorted) =>
            sorted[(sorted.length * .95).ceil() - 1];
        return {
          'frames': samples.length,
          'ui_p95_ms': p95(uiMillis),
          'raster_p95_ms': p95(rasterMillis),
          'ui_or_raster_over_16_67_ms': samples
              .where(
                (frame) =>
                    frame.buildDuration.inMicroseconds > 16667 ||
                    frame.rasterDuration.inMicroseconds > 16667,
              )
              .length,
        };
      }

      final pinch = await sample(() async {
        final first = await tester.startGesture(middle - const Offset(45, 0));
        final second = await tester.startGesture(middle + const Offset(45, 0));
        for (var index = 0; index < 100; index++) {
          final progress = (index % 40 - 20).abs().toDouble();
          final slide = Offset(progress * 2, progress);
          final span = Offset(29 + progress * 2, 0);
          await first.moveTo(middle + slide - span);
          await second.moveTo(middle + slide + span);
          await tester.pump(const Duration(milliseconds: 17));
        }
        await first.up();
        await second.up();
      });

      await tester.tap(find.byTooltip('Đặt lại góc nhìn'));
      await tester.pumpAndSettle();
      final rotation = await sample(() async {
        final finger = await tester.startGesture(middle + const Offset(0, -95));
        for (var step = 0; step < 100; step++) {
          final angle = -math.pi / 2 + step * math.pi / 35;
          await finger.moveTo(middle + Offset.fromDirection(angle, 95));
          await tester.pump(const Duration(milliseconds: 17));
        }
        await finger.up();
      });
      await tester.tap(find.byKey(const Key('find-adjacent')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('accept-adjacent-seats')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xem góc nhìn từ ghế'));
      await tester.pumpAndSettle();
      final panorama = find.byKey(const Key('seat-panorama'));
      await tester.ensureVisible(panorama);
      await tester.pumpAndSettle();
      final at = tester.getCenter(panorama);
      final preview = await sample(() async {
        for (var sweep = 0; sweep < 8; sweep++) {
          final finger = await tester.startGesture(at - const Offset(110, 0));
          for (var step = 1; step <= 17; step++) {
            await finger.moveTo(at + Offset(-110 + step * 12, 0));
            await tester.pump(const Duration(milliseconds: 17));
          }
          await finger.up();
        }
      });
      binding.reportData = {
        'mode': kProfileMode ? 'profile' : 'debug',
        'pinch': pinch,
        'rotation': rotation,
        'preview': preview,
      };
    },
  );
}
