import 'dart:math' as math;
import 'dart:ui';

import '../domain/stadium.dart';
import '../state/camera_controller.dart';

class SeatHitTester {
  const SeatHitTester(this.stadium);

  final Stadium stadium;

  Seat? at(
    Offset screen,
    CameraController camera, {
    required bool Function(Seat) matches,
  }) {
    if (!(Offset.zero & camera.viewport).contains(screen)) return null;

    final world = camera.toWorld(screen);
    // Rows are 21 world units apart. Two expanded circles still have a gap.
    final tolerance = math.min(2.4, 3 / camera.scale);
    final radius = Seat.radius + tolerance;
    var nearestDistance = radius * radius;
    Seat? nearest;
    for (final seat in stadium.seats) {
      if (!matches(seat)) continue;
      final distance = (world - seat.worldCenter).distanceSquared;
      if (distance <= nearestDistance) {
        nearestDistance = distance;
        nearest = seat;
      }
    }
    return nearest;
  }
}
