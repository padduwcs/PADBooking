import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:stadium_booking/stadium/data/mock_stadium.dart';
import 'package:stadium_booking/stadium/domain/stadium.dart';
import 'package:stadium_booking/stadium/rendering/seat_hit_tester.dart';
import 'package:stadium_booking/stadium/domain/stadium_geometry.dart';
import 'package:stadium_booking/stadium/state/camera_controller.dart';

void main() {
  final stadium = createMockStadium();
  final seat = stadium.byId['V1-A01']!;
  final hitTester = SeatHitTester(stadium);
  late CameraController camera;

  setUp(
    () =>
        camera = CameraController(stadium.bounds)..resize(const Size(408, 512)),
  );
  tearDown(() => camera.dispose());

  Seat? hit(Offset screen) =>
      hitTester.at(screen, camera, matches: (_) => true);

  test('converts both coordinate spaces and round trips', () {
    const world = Offset(243.5, 346.2);
    const screen = Offset(61, 89);
    expect(camera.toScreen(world), world * camera.scale + camera.offset);
    expect(camera.toWorld(screen), (screen - camera.offset) / camera.scale);
    expect(
      (camera.toWorld(camera.toScreen(world)) - world).distance,
      lessThan(1e-9),
    );
    expect(
      (camera.toScreen(camera.toWorld(screen)) - screen).distance,
      lessThan(1e-9),
    );
  });

  test('moving off-center focal point keeps the world anchor', () {
    camera.moveTo(CameraPose(stadium.bounds.center, 2));
    const previous = Offset(123, 189);
    const current = Offset(131, 206);
    final anchor = camera.toWorld(previous);
    camera.transform(previous, current, 1.24);
    expect((camera.toScreen(anchor) - current).distance, lessThan(1e-8));
  });

  test('keeps upright badges whole at the edge of a rotated viewport', () {
    camera.rotateBy(.6);
    Rect badgeAt(Offset center) =>
        Rect.fromCenter(center: camera.toWorld(center), width: 62, height: 38);

    const center = Offset(52, 46);
    final badge = camera.visibleUprightBounds(badgeAt(center))!;
    expect((badge.center - center).distance, lessThan(1e-8));
    expect(badge.width, closeTo(62 * camera.scale, 1e-8));
    expect(camera.visibleUprightBounds(badgeAt(const Offset(6, 46))), isNull);
  });

  test('zoom limits and pan bounds hold for both viewport orientations', () {
    for (final viewport in [const Size(408, 512), const Size(720, 265)]) {
      camera.resize(viewport);
      final center = camera.viewportCenter;
      camera.transform(center, center, 99);
      expect(camera.zoom, closeTo(CameraController.maxZoom, 1e-9));
      for (final pan in [
        const Offset(100000, 100000),
        const Offset(-100000, -100000),
      ]) {
        camera.transform(center, center + pan, 1);
        final visibleBounds = Rect.fromPoints(
          camera.toScreen(stadium.bounds.topLeft),
          camera.toScreen(stadium.bounds.bottomRight),
        );
        expect(visibleBounds.overlaps(Offset.zero & viewport), isTrue);
        expect(visibleBounds.left, lessThanOrEqualTo(16.001));
        expect(
          visibleBounds.right,
          greaterThanOrEqualTo(viewport.width - 16.001),
        );
      }
      camera.transform(center, center, .001);
      expect(camera.zoom, closeTo(CameraController.minZoom, 1e-9));
      expect(
        (camera.toScreen(stadium.bounds.center) - center).distance,
        lessThan(1e-8),
      );
    }
  });

  test(
    'resize preserves relative zoom and the visible center within limits',
    () {
      const target = Offset(387, 340);
      camera.moveTo(const CameraPose(target, 3));
      camera.resize(const Size(730, 312));
      expect(camera.zoom, closeTo(3, 1e-9));
      expect((camera.pose.center - target).distance, lessThan(1e-8));
    },
  );

  test('matches actual position before and after pan, zoom, and reset', () {
    expect(hit(camera.toScreen(seat.worldCenter)), seat);
    camera.transform(camera.viewportCenter, camera.viewportCenter, 2.6);
    final nearSeat = camera.toScreen(seat.worldCenter);
    camera.transform(nearSeat, camera.viewportCenter, 1);
    expect(hit(camera.toScreen(seat.worldCenter)), seat);
    final target = camera.toScreen(seat.worldCenter);
    camera.transform(target, target, 1.4);
    expect(hit(camera.toScreen(seat.worldCenter)), seat);
    camera.moveTo(camera.overview);
    expect(hit(camera.toScreen(seat.worldCenter)), seat);
  });

  test('rotated coordinates preserve pinch anchor, viewport and seat hits', () {
    camera.moveTo(CameraPose(seat.worldCenter, 2.7, angle: math.pi / 2));
    expect(hit(camera.toScreen(seat.worldCenter + const Offset(0, 5.9))), seat);
    final screen = camera.toScreen(seat.worldCenter);
    const shift = Offset(13, 9);
    camera.transform(screen, screen + shift, 1.13);
    expect(
      (camera.toScreen(seat.worldCenter) - screen - shift).distance,
      lessThan(1e-8),
    );
    expect(hit(camera.toScreen(seat.worldCenter)), seat);
    final angle = camera.angle;
    camera.resize(const Size(568, 320));
    expect(camera.angle, angle);
    expect(camera.visibleWorld.contains(seat.worldCenter), isTrue);
    expect(hit(camera.toScreen(seat.worldCenter)), seat);
    camera.moveTo(camera.overview);
    expect(camera.angle, 0);
  });

  test('accepts edge and conservative tolerance but rejects gap and filtered positions', () {
    camera.moveTo(CameraPose(seat.worldCenter, 4));
    for (final delta in [Seat.radius - .05, Seat.radius + .05]) {
      expect(hit(camera.toScreen(seat.worldCenter + Offset(delta, 0))), seat);
    }
    final next = stadium.byId['V1-A02']!;
    expect(
      hit(
        camera.toScreen(Offset.lerp(seat.worldCenter, next.worldCenter, .5)!),
      ),
      isNull,
    );
    expect(
      hit(
        camera.toScreen(
          Offset.lerp(
            seat.worldCenter,
            stadium.byId['V1-B01']!.worldCenter,
            .5,
          )!,
        ),
      ),
      isNull,
    );
    final point = camera.toScreen(seat.worldCenter);
    expect(hitTester.at(point, camera, matches: (_) => false), isNull);
    expect(hit(const Offset(-.1, 10)), isNull);
  });

  test(
    'curved section hit testing preserves radial aisles and the tier concourse',
    () {
      final geometry = StadiumSectionGeometry(stadium);
      for (final stand in StadiumStand.values) {
        final angle = StadiumGeometry.angleOf(stand);
        expect(geometry.at(StadiumGeometry.ringPoint(angle, .50)), isNull);
        for (final depth in [.25, .75]) {
          expect(
            geometry.at(StadiumGeometry.ringPoint(angle + math.pi / 4, depth)),
            isNull,
          );
        }
        expect(geometry.at(StadiumGeometry.standLabelCenter(stand)), isNull);
      }
      for (final section in stadium.sections) {
        expect(geometry.at(StadiumGeometry.sectionCenter(section)), section);
        for (final seat in stadium.seats.where(
          (seat) => seat.section == section,
        )) {
          expect(hit(camera.toScreen(seat.worldCenter)), seat);
        }
      }
    },
  );
}
