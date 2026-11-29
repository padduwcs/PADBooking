import 'dart:math' as math;
import 'dart:ui';

import 'stadium.dart';

/// The field, walkways, seats and projected view share one plan.
abstract final class StadiumGeometry {
  static const bounds = Rect.fromLTWH(0, 0, 720, 720);
  static const middle = Offset(360, 360);
  static const pitch = Rect.fromLTRB(234, 284, 486, 436);
  static const goalDepth = 7.0;
  static const roofEdge = 1.20;
  static const roofInner = 1.025;
  static const tierGapStart = .455;
  static const tierGapEnd = .545;
  static const halfStandAngle = math.pi / 4 - .027;
  static const rowLabelRadius = 6.0;
  static const sectionLabelRadius = 9.5;
  static final cameraFootprint = [
    for (var i = 0; i < 64; i++) ringPoint(i * math.pi / 32, roofEdge),
  ];

  static double angleOf(StadiumStand stand) => (stand.index - 1) * math.pi / 2;

  static Offset ringPoint(double angle, double depth) {
    final x = math.cos(angle);
    final y = math.sin(angle);
    final inner = _outlinePoint(x, y, 158, 108, 3.4);
    final outer = _outlinePoint(x, y, 320, 313, 2.04);
    return middle + Offset.lerp(inner, outer, depth)!;
  }

  static Offset _outlinePoint(
    double x,
    double y,
    double rx,
    double ry,
    double exponent,
  ) {
    final radial = math.pow(
      math.pow(x.abs(), exponent) + math.pow(y.abs(), exponent),
      -1 / exponent,
    );
    return Offset(x * rx * radial, y * ry * radial);
  }

  static (double, double) tierBounds(StadiumTier tier) => switch (tier) {
    StadiumTier.lower => (0, tierGapStart),
    StadiumTier.upper => (tierGapEnd, 1),
  };

  static double rowDepth(StadiumTier tier, int row) {
    final (inner, outer) = tierBounds(tier);
    return lerpDouble(inner, outer, .093 + row * .2035)!;
  }

  static double deckElevation(StadiumTier tier, double depth) {
    final (inner, outer) = tierBounds(tier);
    final fraction = (depth - inner) / (outer - inner);
    return tier == StadiumTier.lower ? 4 + fraction * 24 : 39 + fraction * 28;
  }

  static List<Offset> rowSeats(StadiumSection section, int row) {
    const count = StadiumSection.positionsPerRow;
    final curve = _sectionArc(section, rowDepth(section.tier, row));
    // Give shorter rows enough room for their labels while keeping the
    // longer rows spread across their section.
    final edgeMargin = curve.length * .077;
    final stagger = row.isEven ? -4.7 : 4.7;
    final first = math.max(24.5, edgeMargin) + stagger;
    final last = curve.length - math.max(30.25, edgeMargin) + stagger;
    return [
      for (var column = 0; column < count; column++)
        curve
            .getTangentForOffset(first + (last - first) * column / (count - 1))!
            .position,
    ];
  }

  static Offset rowLabelCenter(StadiumSection section, int row) => _sectionArc(
    section,
    rowDepth(section.tier, row),
  ).getTangentForOffset(7)!.position;

  static Offset sectionLabelCenter(StadiumSection section) {
    final depth = (rowDepth(section.tier, 2) + rowDepth(section.tier, 3)) / 2;
    final curve = _sectionArc(section, depth);
    return curve.getTangentForOffset(curve.length - 9.5)!.position;
  }

  static PathMetric _sectionArc(StadiumSection section, double depth) => arc(
    angleOf(section.stand) - halfStandAngle,
    halfStandAngle * 2,
    depth,
  ).computeMetrics().single;

  static Offset sectionCenter(StadiumSection section) {
    final (inner, outer) = tierBounds(section.tier);
    return ringPoint(angleOf(section.stand), (inner + outer) / 2);
  }

  static Offset standLabelCenter(StadiumStand stand) =>
      ringPoint(angleOf(stand), roofEdge - .01);

  static Rect standLabelBounds(StadiumStand stand) =>
      Rect.fromCenter(center: standLabelCenter(stand), width: 62, height: 38);

  static Path ring(double depth) => arc(0, 2 * math.pi, depth)..close();

  static Path arc(double start, double sweep, double depth) =>
      Path()..addPolygon(_arcPoints(start, sweep, depth).toList(), false);

  static Path sectionShape(StadiumSection section) {
    final (inner, outer) = tierBounds(section.tier);
    final start = angleOf(section.stand) - halfStandAngle;
    final sweep = halfStandAngle * 2;
    return Path()..addPolygon([
      ..._arcPoints(start, sweep, outer),
      ..._arcPoints(start + sweep, -sweep, inner),
    ], true);
  }

  static Iterable<Offset> _arcPoints(
    double start,
    double sweep,
    double depth,
  ) sync* {
    final steps = (sweep.abs() * 24).ceil();
    for (var step = 0; step <= steps; step++) {
      yield ringPoint(start + sweep * step / steps, depth);
    }
  }
}

/// The same cached section paths drive the painter and hit-testing.
class StadiumSectionGeometry {
  StadiumSectionGeometry(Stadium stadium)
    : shapes = Map.unmodifiable({
        for (final section in stadium.sections)
          section: StadiumGeometry.sectionShape(section),
      });

  final Map<StadiumSection, Path> shapes;

  StadiumSection? at(Offset point) {
    for (final entry in shapes.entries) {
      if (entry.value.contains(point)) return entry.key;
    }
    return null;
  }
}
