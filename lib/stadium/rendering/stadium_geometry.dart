import 'dart:ui';

import '../domain/stadium.dart';

abstract final class StadiumGeometry {
  static final sectionShape = RRect.fromRectAndRadius(
    StadiumSection.bounds,
    const Radius.circular(StadiumSection.cornerRadius),
  );

  static const middle = Offset(360, 330);
  static const pitch = Rect.fromLTRB(210, 227, 510, 433);

  static StadiumSection? sectionAt(Stadium stadium, Offset world) {
    for (final section in stadium.sections) {
      if (sectionShape.contains(section.toLocal(world))) return section;
    }
    return null;
  }
}
