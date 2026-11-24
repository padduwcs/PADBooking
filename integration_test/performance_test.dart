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
    'samples UI and raster frame timings during animated pan and pinch',
    (tester) async {
      await tester.pumpWidget(const StadiumBookingApp());
      await tester.pumpAndSettle();
      final surface = find.byKey(StadiumCanvas.surfaceKey);
      final middle = tester.getCenter(surface);
      await tester.tap(find.byTooltip('Phóng to'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Phóng to'));
      await tester.pumpAndSettle();

      final samples = <FrameTiming>[];
      final scheduler = SchedulerBinding.instance;
      scheduler.addTimingsCallback(samples.addAll);
      try {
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
        await tester.pumpAndSettle();
        // The profile engine batches timing callbacks.
        await Future<void>.delayed(const Duration(milliseconds: 1150));
      } finally {
        scheduler.removeTimingsCallback(samples.addAll);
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
      binding.reportData = {
        'mode': kProfileMode ? 'profile' : 'debug',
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
    },
  );
}
