import 'dart:math' as math;
import 'dart:ui';

import 'stadium.dart';

/// Shared plan geometry for the map, inventory, and seat sightlines.
abstract final class StadiumGeometry {
  static const bounds = Rect.fromLTWH(0, 0, 720, 580);
  static const middle = Offset(360, 290);
  static const pitch = Rect.fromLTRB(198, 194, 522, 386);
  static const goalDepth = 7.0;
  static const halfSectionAngle = math.pi / 8 - .028;
  static const _innerX = 205.0;
  static const _innerY = 144.0;
  static const _outerX = 325.0;
  static const _outerY = 243.0;
  static const _exponent = 3.2;

  static Offset ringPoint(double angle, double depth) {
    final x = math.cos(angle);
    final y = math.sin(angle);
    final edge = math.pow(
      math.pow(x.abs(), _exponent) + math.pow(y.abs(), _exponent),
      -1 / _exponent,
    );
    return middle +
        Offset(
          x * edge * lerpDouble(_innerX, _outerX, depth)!,
          y * edge * lerpDouble(_innerY, _outerY, depth)!,
        );
  }

  static double rowDepth(int row) => .12 + .19 * row;

  static Offset seatCenter(StadiumSection section, int row, int column) =>
      ringPoint(section.angle + (column - 2) * .132, rowDepth(row));

  static Offset labelCenter(StadiumSection section) =>
      ringPoint(section.angle, 1.16);

  static Path ring(double depth) => arc(0, 2 * math.pi, depth)..close();

  static Path arc(double start, double sweep, double depth) =>
      Path()..addPolygon(_arcPoints(start, sweep, depth).toList(), false);

  static Path sectionShape(StadiumSection section) {
    final start = section.angle - halfSectionAngle;
    final sweep = halfSectionAngle * 2;
    return Path()..addPolygon([
      ..._arcPoints(start, sweep, 1),
      ..._arcPoints(start + sweep, -sweep, 0),
    ], true);
  }

  static Iterable<Offset> _arcPoints(
    double start,
    double sweep,
    double depth,
  ) sync* {
    final steps = (sweep.abs() * 22).ceil();
    for (var step = 0; step <= steps; step++) {
      yield ringPoint(start + sweep * step / steps, depth);
    }
  }

  static Rect labelBounds(StadiumSection section) =>
      Rect.fromCenter(center: labelCenter(section), width: 35, height: 20);
}

/// Precomputes the same boundaries used for drawing and section hit-testing.
class StadiumSectionGeometry {
  StadiumSectionGeometry(Stadium stadium)
    : shapes = Map.unmodifiable({
        for (final section in stadium.sections)
          section: StadiumGeometry.sectionShape(section),
      });

  final Map<StadiumSection, Path> shapes;

  StadiumSection? at(Offset point) {
    for (final entry in shapes.entries) {
      if (entry.value.contains(point) ||
          StadiumGeometry.labelBounds(entry.key).contains(point)) {
        return entry.key;
      }
    }
    return null;
  }
}
