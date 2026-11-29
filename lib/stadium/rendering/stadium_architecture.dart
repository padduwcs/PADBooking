part of 'stadium_intro_painter.dart';

typedef _Vertex = (Offset plan, double height);

class _StadiumArchitecture {
  _StadiumArchitecture(Iterable<StadiumSection> sections, {required this.day}) {
    final types = {
      for (final section in sections)
        (section.stand, section.tier): section.type,
    };
    for (var i = 0; i < _segments; i++) {
      _facade(i);
      _bowl(i, types);
      _roof(i);
    }
    _engraveFacade();
    _positions = Float32List(_points.length * 2);
    _materials = Int32List.fromList(_colors);
    _drawOrder = Uint16List(
      _surfaces.fold(0, (total, face) => total + (face.quad ? 6 : 3)),
    );
  }

  static const _segments = 120;
  static const _step = 2 * math.pi / _segments;
  static const _rim = StadiumGeometry.roofEdge;
  static const _lip = StadiumGeometry.roofInner;
  final bool day;
  final _points = <_Vertex>[];
  final _colors = <int>[];
  final _surfaces = <_Surface>[];
  final _rings = <double, List<Offset>>{};
  late final Float32List _positions;
  late final Int32List _materials;
  late final Uint16List _drawOrder;

  Offset _ring(double depth, int edge) => _rings.putIfAbsent(
    depth,
    () => List.generate(
      _segments,
      (i) => StadiumGeometry.ringPoint(i * _step, depth),
    ),
  )[edge % _segments];

  _Vertex _point(double edge, double depth, double height) =>
      (StadiumGeometry.ringPoint(edge * _step, depth), height);

  void _face(_Vertex a, _Vertex b, _Vertex c, Color material, [_Vertex? d]) {
    final start = _points.length;
    final color = material.toARGB32();
    _points.addAll([a, b, c, ?d]);
    _colors.addAll([color, color, color, if (d != null) color]);
    _surfaces.add(
      _Surface(
        start,
        quad: d != null,
        center:
            (a.$1 + b.$1 + c.$1 + (d?.$1 ?? Offset.zero)) / (d == null ? 3 : 4),
        height: (a.$2 + b.$2 + c.$2 + (d?.$2 ?? 0)) / (d == null ? 3 : 4),
      ),
    );
  }

  void _band(
    int edge,
    double near,
    double low,
    double far,
    double high,
    Color color,
  ) {
    _face(
      (_ring(near, edge), low),
      (_ring(far, edge), high),
      (_ring(far, edge + 1), high),
      color,
      (_ring(near, edge + 1), low),
    );
  }

  void _panel(
    double start,
    double end,
    double depth,
    double low,
    double high,
    Color color,
  ) {
    _face(
      _point(start, depth, low),
      _point(start, depth, high),
      _point(end, depth, high),
      color,
      _point(end, depth, low),
    );
  }

  Color _metal(int i, Color shadow, Color highlight) => Color.lerp(
    shadow,
    highlight,
    .5 + .5 * math.cos((i + .5) * _step - 3.25),
  )!;

  void _facade(int i) {
    final bronze = _metal(
      i,
      day ? const Color(0xFF72502E) : const Color(0xFF3A2A23),
      day ? const Color(0xFFD2A060) : const Color(0xFFA37348),
    );
    final trim = _metal(
      i,
      day ? const Color(0xFF966639) : const Color(0xFF9B6536),
      day ? const Color(0xFFF4D294) : const Color(0xFFF2BA71),
    );
    final concrete = day ? const Color(0xFFBEB399) : const Color(0xFF64594A);
    final arcade = day ? const Color(0xFF584435) : const Color(0xFF302B29);
    _band(i, 1.14, 1, 1.187, 1, concrete);
    _band(
      i,
      1.135,
      7,
      1.14,
      1,
      day ? const Color(0xFF91806C) : const Color(0xFF423D35),
    );
    _band(i, 1.083, 7, 1.135, 7, concrete);
    _band(i, 1.081, 8, 1.081, 31, i % 4 == 0 ? trim : arcade);
    _band(i, 1.083, 31, 1.102, 34, bronze);
    _band(i, 1.102, 34, 1.102, 43, arcade);
    _band(i, 1.102, 43, 1.091, 47, trim);
    if (i.isEven) {
      _face(
        _point(i.toDouble(), 1.108, 34),
        _point(i + 2.0, 1.108, 34),
        _point(i + 1.0, 1.108, 43),
        trim,
      );
    }
    final glass = Color.lerp(bronze, arcade, i % 5 == 0 ? .44 : .13)!;
    _band(i, 1.088, 47, 1.088, 113, glass);
    _band(i, 1.091, 51, 1.091, 53, bronze);
    _band(i, 1.091, 103, 1.091, 105, bronze);
    _panel(i + .14, i + .34, 1.093, 53, 104, Color.lerp(bronze, trim, .50)!);
    _panel(i + .65, i + .76, 1.093, 53, 104, Color.lerp(bronze, trim, .24)!);
    _band(i, 1.089, 112, 1.099, 116, trim);
    _band(i, 1.099, 116, 1.103, 121, bronze);
    _band(i, 1.103, 121, 1.145, 130, Color.lerp(bronze, arcade, .35)!);
    _band(
      i,
      1.145,
      130,
      1.183,
      141,
      Color.lerp(bronze, trim, i.isEven ? .27 : .18)!,
    );
    _band(i, 1.157, 133.1, 1.168, 136, Color.lerp(bronze, trim, .62)!);
    _band(i, 1.183, 141, _rim, 149, trim);
  }

  void _engraveFacade() {
    for (var i = 8; i < _segments; i += 20) {
      final edge = i.toDouble();
      final gold = _metal(i, const Color(0xFFAA7740), const Color(0xFFF5CB81));
      _panel(edge - 1.6, edge + 1.6, 1.096, 51, 111, const Color(0xFF583824));
      for (final side in [-1.28, 1.13]) {
        _panel(edge + side, edge + side + .15, 1.100, 51, 111, gold);
      }
      for (var row = 0; row < 5; row++) {
        final z = 54 + 11.0 * row;
        _face(
          _point(edge, 1.101, z + 8),
          _point(edge - .86, 1.101, z + 4),
          _point(edge, 1.101, z),
          gold,
          _point(edge + .86, 1.101, z + 4),
        );
        _face(
          _point(edge, 1.105, z + 6.2),
          _point(edge - .48, 1.105, z + 4),
          _point(edge, 1.105, z + 1.8),
          const Color(0xFF583824),
          _point(edge + .48, 1.105, z + 4),
        );
      }
    }
  }

  void _bowl(int i, Map<(StadiumStand, StadiumTier), SectionType> types) {
    final stand = StadiumStand.values[((i + 15) ~/ 30 + 1) % 4];
    final aisle = (i + 16) % 30 < 2;
    final concrete = day ? const Color(0xFFBCAD93) : const Color(0xFF605B4F);
    for (final tier in StadiumTier.values) {
      final (inner, outer) = StadiumGeometry.tierBounds(tier);
      final type = types[(stand, tier)]!;
      final base = day ? StadiumPalette.zone(type) : StadiumPalette.deck(type);
      final tone = _metal(i, const Color(0xFF242930), const Color(0xFF998169));
      final seat = Color.lerp(base, tone, day ? .48 : .33)!;
      const rows = 7;
      for (var row = 0; row < rows; row++) {
        final near = lerpDouble(inner, outer, row / rows)!;
        final far = lerpDouble(inner, outer, (row + 1) / rows)!;
        final low = StadiumGeometry.deckElevation(tier, near) * 1.46;
        final high = StadiumGeometry.deckElevation(tier, far) * 1.46;
        final tread = aisle
            ? concrete
            : Color.lerp(seat, concrete, (i + row) % 3 == 0 ? .22 : .09)!;
        _band(i, near, low, far, low, tread);
        _band(
          i,
          far,
          low,
          far,
          high,
          Color.lerp(tread, const Color(0xFF292A29), .43)!,
        );
      }
    }
    const gapIn = StadiumGeometry.tierGapStart;
    const gapOut = StadiumGeometry.tierGapEnd;
    _band(i, gapIn, 41, gapOut, 41, concrete);
    _band(
      i,
      gapOut,
      41,
      gapOut,
      57,
      day ? const Color(0xFF927B5D) : const Color(0xFF46413C),
    );
    _band(i, 1, 98, _lip, 98, concrete);
    _band(
      i,
      _lip,
      98,
      _lip,
      136,
      day ? const Color(0xFF5C5145) : const Color(0xFF342D29),
    );
  }

  void _roof(int i) {
    final copper = _metal(
      i,
      day ? const Color(0xFF8A633C) : const Color(0xFF9A612E),
      day ? const Color(0xFFE9BA76) : const Color(0xFFF3AA4E),
    );
    final gilt = _metal(
      i,
      day ? const Color(0xFFB88A52) : const Color(0xFFBF874A),
      day ? const Color(0xFFFFDA9D) : const Color(0xFFFFD894),
    );
    _band(i, _lip, 136, _lip, 142, i % 3 == 0 ? gilt : copper);
    _band(i, _lip, 142, 1.060, 144, gilt);
    _band(
      i,
      1.060,
      144,
      1.177,
      150,
      Color.lerp(copper, gilt, i.isEven ? .28 : .38)!,
    );
    _band(i, 1.177, 150, _rim, 151, gilt);
    if (i.isEven) {
      _face(
        _point(i + .20, 1.164, 150.2),
        _point(i + 1.80, 1.164, 150.2),
        _point(i + 1.0, 1.074, 145.0),
        Color.lerp(copper, const Color(0xFF63452C), .36)!,
      );
    }
  }

  Vertices project(_StadiumProjection view) {
    for (var i = 0; i < _points.length; i++) {
      final (position, height) = _points[i];
      final point = view.project(position, height);
      _positions[2 * i] = point.dx;
      _positions[2 * i + 1] = point.dy;
    }
    final depthX = view.sinTurn * view.sinTilt;
    final depthY = view.cosTurn * view.sinTilt;
    for (final face in _surfaces) {
      face.depth =
          face.center.dx * depthX +
          face.center.dy * depthY +
          face.height * view.cosTilt;
    }
    _surfaces.sort(_compareDepth);
    var index = 0;
    for (final face in _surfaces) {
      final v = face.start;
      _drawOrder[index++] = v;
      _drawOrder[index++] = v + 1;
      _drawOrder[index++] = v + 2;
      if (face.quad) {
        _drawOrder[index++] = v;
        _drawOrder[index++] = v + 2;
        _drawOrder[index++] = v + 3;
      }
    }
    return Vertices.raw(
      VertexMode.triangles,
      _positions,
      colors: _materials,
      indices: _drawOrder,
    );
  }

  static int _compareDepth(_Surface a, _Surface b) => a.depth == b.depth
      ? a.start.compareTo(b.start)
      : a.depth.compareTo(b.depth);
}

class _Surface {
  _Surface(
    this.start, {
    required this.quad,
    required this.center,
    required this.height,
  });

  final int start;
  final bool quad;
  final Offset center;
  final double height;
  double depth = 0;
}
