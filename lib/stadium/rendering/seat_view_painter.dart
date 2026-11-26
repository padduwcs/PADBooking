import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../domain/stadium_geometry.dart';
import 'stadium_palette.dart';

typedef _Vertex = (Offset, double);

class SeatViewPainter extends CustomPainter {
  SeatViewPainter(this.seat, this.yaw, {required this.day})
    : super(repaint: yaw) {
    final sightline = StadiumGeometry.middle - seat.worldCenter;
    _heading = math.atan2(sightline.dy, sightline.dx);
    final tier = seat.section.tier;
    final row = seat.row.codeUnitAt(0) - 'A'.codeUnitAt(0);
    final depth = StadiumGeometry.rowDepth(tier, row);
    _eye = StadiumGeometry.deckElevation(tier, depth) + 7.5;
    _tilt = math.atan2(_eye, sightline.distance) * .84;
    _makeStadium();
    _makePitch();
  }

  final Seat seat;
  final ValueNotifier<double> yaw;
  final bool day;

  late final double _heading;
  late final double _eye;
  late final double _tilt;
  static const _segments = 80;
  final _rings = <double, List<Offset>>{};
  final _faces = <_Face>[];
  final _visibleFaces = <(_Face, double)>[];
  final _fieldLines = <(_Vertex, _Vertex, Color, double)>[];
  final _grass = <(List<_Vertex>, Color)>[];
  final _ground = _corners(StadiumGeometry.bounds.inflate(240));
  final _path = Path();
  final _paint = Paint()..strokeCap = StrokeCap.round;
  final _clip = <_ViewPoint>[];

  Size _shaderSize = Size.zero;
  late ui.Shader _sky;
  late ui.Shader _vignette;

  Color _light(Color sun, Color night) => day ? sun : night;

  Offset _rim(double depth, int edge) => _rings.putIfAbsent(
    depth,
    () => List.generate(
      _segments,
      (index) =>
          StadiumGeometry.ringPoint(index * 2 * math.pi / _segments, depth),
    ),
  )[edge % _segments];

  void _panel(
    int segment,
    double inner,
    double innerHeight,
    double outer,
    double outerHeight,
    Color color, {
    List<_Vertex> seats = const [],
  }) {
    _faces.add(
      _Face(
        [
          (_rim(inner, segment), innerHeight),
          (_rim(outer, segment), outerHeight),
          (_rim(outer, segment + 1), outerHeight),
          (_rim(inner, segment + 1), innerHeight),
        ],
        color,
        seats,
      ),
    );
  }

  void _makeStadium() {
    for (var segment = 0; segment < _segments; segment++) {
      final angle = (segment + .5) * 2 * math.pi / _segments;
      final aisle = (segment % 20 - 9.5).abs() < 1;
      final sunlight = (math.cos(angle + .9) + 1) * (day ? .055 : .025);
      Color shade(Color color) =>
          Color.lerp(color, StadiumPalette.onDark, sunlight)!;

      final wall = _light(const Color(0xFF978269), const Color(0xFF544941));
      _panel(segment, 1.02, 53, 1.02, 85, shade(wall));
      _panel(
        segment,
        1.019,
        64,
        1.019,
        66,
        shade(Color.lerp(wall, Colors.black, .32)!),
      );
      _panel(
        segment,
        1.019,
        70,
        1.019,
        71,
        shade(Color.lerp(wall, Colors.black, .30)!),
      );

      final canopy = _light(const Color(0xFFD3AC77), const Color(0xFF735539));
      _panel(
        segment,
        StadiumGeometry.roofInner,
        81,
        StadiumGeometry.roofEdge,
        91,
        shade(segment.isEven ? canopy : Color.lerp(canopy, Colors.black, .12)!),
      );
      _panel(
        segment,
        StadiumGeometry.roofInner,
        78.5,
        StadiumGeometry.roofInner,
        82,
        _light(const Color(0xFFAD8452), const Color(0xFFDAA359)),
      );
      if (!day && segment.isEven) {
        _panel(segment, 1.019, 79.3, 1.019, 80.4, const Color(0xFFFFE5A9));
      }

      final walkway = _light(const Color(0xFFBBB39B), const Color(0xFF5B6361));
      _panel(segment, .455, 28, .545, 28, shade(walkway));
      _panel(
        segment,
        .545,
        28,
        .545,
        39,
        shade(Color.lerp(walkway, Colors.black, .32)!),
      );

      for (final tier in StadiumTier.values.reversed) {
        final (inner, outer) = StadiumGeometry.tierBounds(tier);
        final upper = tier == StadiumTier.upper;
        final base = upper
            ? _light(const Color(0xFF587D8D), const Color(0xFF374F65))
            : _light(const Color(0xFF739187), const Color(0xFF405E64));
        final fascia = _light(const Color(0xFFC2B194), const Color(0xFF7D694D));
        final deck = StadiumGeometry.deckElevation(tier, inner);
        _panel(
          segment,
          inner - .001,
          upper ? deck - 6 : 0,
          inner - .001,
          deck,
          shade(fascia),
        );
        _panel(
          segment,
          inner - .003,
          deck + 3.6,
          inner - .003,
          deck + 4,
          _light(const Color(0xFFB9BDB1), const Color(0xFF83938D)),
        );
        if (segment.isEven && !aisle) {
          _panel(
            segment,
            inner - .002,
            deck,
            inner - .002,
            deck + 3.7,
            _light(const Color(0x197A897D), const Color(0x1E97ADA4)),
          );
        }
        for (var row = 0; row < 5; row++) {
          final near = ui.lerpDouble(inner, outer, row / 5)!;
          final far = ui.lerpDouble(inner, outer, (row + 1) / 5)!;
          final low = StadiumGeometry.deckElevation(tier, near);
          final high = StadiumGeometry.deckElevation(tier, far);
          final depth = StadiumGeometry.rowDepth(tier, row);
          final tread = row.isEven
              ? base
              : Color.lerp(base, Colors.white, .12)!;
          final surface = aisle
              ? Color.lerp(walkway, Colors.black, row.isEven ? .10 : .17)!
              : tread;
          _panel(
            segment,
            near,
            low,
            far,
            low,
            shade(surface),
            seats: aisle ? const [] : _rowChairs(segment, depth, low, base),
          );
          _panel(
            segment,
            far,
            low,
            far,
            high,
            shade(Color.lerp(surface, Colors.black, .30)!),
          );
        }
      }
    }
  }

  List<_Vertex> _rowChairs(
    int segment,
    double depth,
    double height,
    Color base,
  ) {
    final distant = <_Vertex>[];
    for (var index = 0; index < 3; index++) {
      final angle = (segment + (index + .5) / 3) * 2 * math.pi / _segments;
      final center = StadiumGeometry.ringPoint(angle, depth);
      if ((center - seat.worldCenter).distanceSquared <= 64 * 64) {
        final color = Color.lerp(
          base,
          _light(const Color(0xFFE0E5DB), const Color(0xFFA7BBAF)),
          segment.isEven ? .36 : .48,
        )!;
        _chair(center, height, color);
      } else {
        distant.add((center, height + 1.8));
      }
    }
    return distant;
  }

  void _chair(Offset center, double floor, Color color) {
    final facing = StadiumGeometry.middle - center;
    final forward = facing / facing.distance;
    final across = Offset(-forward.dy, forward.dx);
    _Vertex point(double lateral, double depth, double height) =>
        (center + across * lateral + forward * depth, floor + height);

    _faces.add(
      _Face(
        [
          point(-1.12, -.78, .74),
          point(1.12, -.78, .74),
          point(1.03, .86, .74),
          point(-1.03, .86, .74),
        ],
        Color.lerp(color, Colors.black, .11)!,
        const [],
      ),
    );
    _faces.add(
      _Face(
        [
          point(-1.12, -.81, .67),
          point(1.12, -.81, .67),
          point(.93, -1.08, 2.65),
          point(-.93, -1.08, 2.65),
        ],
        color,
        const [],
      ),
    );
    _faces.add(
      _Face(
        [
          point(-.93, -1.08, 2.65),
          point(.93, -1.08, 2.65),
          point(.89, -.94, 2.78),
          point(-.89, -.94, 2.78),
        ],
        Color.lerp(color, StadiumPalette.onDark, .20)!,
        const [],
      ),
    );
  }

  void _makePitch() {
    const pitch = StadiumGeometry.pitch;
    final apron = [
      for (var step = 0; step < 64; step++)
        (StadiumGeometry.ringPoint(step * math.pi / 32, 0), 0.0),
    ];
    _grass.add((
      apron,
      _light(const Color(0xFFAAA88C), const Color(0xFF485753)),
    ));
    final border = _light(const Color(0xFFCCC2A3), const Color(0xFF869586));
    for (var step = 0; step < apron.length; step++) {
      _fieldLines.add((
        apron[step],
        apron[(step + 1) % apron.length],
        border,
        1,
      ));
    }
    _grass.add((
      _corners(pitch.inflate(4)),
      _light(const Color(0xFF648A4D), const Color(0xFF365D49)),
    ));
    for (var stripe = 0; stripe < 12; stripe++) {
      final width = pitch.width / 12;
      final rect = Rect.fromLTWH(
        pitch.left + width * stripe,
        pitch.top,
        width,
        pitch.height,
      );
      final green = stripe.isEven
          ? _light(const Color(0xFF5A9854), StadiumPalette.turf)
          : _light(const Color(0xFF70A85B), StadiumPalette.turfStripe);
      _grass.add((_corners(rect), green));
    }
    final paintLine = _light(const Color(0xFFF8F8DA), const Color(0xFFDCF1D3));
    final lines = pitch.deflate(11);
    const center = StadiumGeometry.middle;
    void mark(Offset a, Offset b, [double weight = 1.1]) {
      _fieldLines.add(((a, .02), (b, .02), paintLine, weight));
    }

    void box(Rect rect) {
      mark(rect.topLeft, rect.topRight);
      mark(rect.topRight, rect.bottomRight);
      mark(rect.bottomRight, rect.bottomLeft);
      mark(rect.bottomLeft, rect.topLeft);
    }

    box(lines);
    mark(Offset(center.dx, lines.top), Offset(center.dx, lines.bottom));
    for (var step = 0; step < 36; step++) {
      mark(
        center + Offset.fromDirection(step * math.pi / 18, 25),
        center + Offset.fromDirection((step + 1) * math.pi / 18, 25),
        .9,
      );
    }
    for (final side in [-1, 1]) {
      final edge = side == -1 ? lines.left : lines.right;
      box(
        Rect.fromPoints(
          Offset(edge, center.dy - 49),
          Offset(edge - side * 44, center.dy + 49),
        ),
      );
      box(
        Rect.fromPoints(
          Offset(edge, center.dy - 22),
          Offset(edge - side * 16, center.dy + 22),
        ),
      );
      _goal(edge, side);
    }
  }

  static List<_Vertex> _corners(Rect rect) => [
    (rect.topLeft, 0),
    (rect.topRight, 0),
    (rect.bottomRight, 0),
    (rect.bottomLeft, 0),
  ];

  void _goal(double edge, int side) {
    const high = 8.0;
    const middle = StadiumGeometry.middle;
    final back = edge + side * 7;
    final a = Offset(edge, middle.dy - 16);
    final b = Offset(edge, middle.dy + 16);
    final c = Offset(back, a.dy);
    final d = Offset(back, b.dy);
    final net = const Color(0x73F4F1DC);
    final frame = const Color(0xFFF4F1DC);

    _fieldLines.addAll([
      ((a, 0), (a, high), frame, 1.6),
      ((b, 0), (b, high), frame, 1.6),
      ((a, high), (b, high), frame, 1.6),
      ((a, high), (c, high), net, .8),
      ((b, high), (d, high), net, .8),
      ((c, high), (d, high), net, .8),
    ]);
    for (var index = 0; index <= 8; index++) {
      final y = a.dy + index * 4;
      _fieldLines.add((
        (Offset(edge, y), high),
        (Offset(back, y), high),
        net,
        .55,
      ));
      _fieldLines.add((
        (Offset(back, y), high),
        (Offset(back, y), 0),
        net,
        .55,
      ));
    }
    for (var height = 2.0; height < high; height += 2) {
      _fieldLines.add(((c, height), (d, height), net, .55));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final viewport = Offset.zero & size;
    if (_shaderSize != size) {
      _shaderSize = size;
      _sky = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: day
            ? const [
                Color(0xFF5B9BCD),
                Color(0xFFABD1E4),
                Color(0xFFEEE6CF),
                Color(0xFF7A897B),
              ]
            : const [
                Color(0xFF14243A),
                Color(0xFF385770),
                Color(0xFFBAA184),
                Color(0xFF20342C),
              ],
        stops: const [0, .35, .62, 1],
      ).createShader(viewport);
      _vignette = RadialGradient(
        radius: .75,
        colors: [
          Colors.transparent,
          day ? const Color(0x251A2727) : const Color(0x53101929),
        ],
        stops: const [.47, 1],
      ).createShader(viewport);
    }
    final camera = _Perspective(
      seat.worldCenter,
      _eye,
      _heading + yaw.value,
      _tilt,
      size,
    );
    canvas.save();
    canvas.clipRect(viewport);
    canvas.drawRect(viewport, _paint..shader = _sky);
    _paint.shader = null;
    _polygon(
      canvas,
      camera,
      _ground,
      _light(const Color(0xFFA09C88), const Color(0xFF394743)),
    );

    for (final (vertices, color) in _grass) {
      _polygon(canvas, camera, vertices, color);
    }
    for (final (a, b, color, width) in _fieldLines) {
      _segment(canvas, camera, a, b, color, width);
    }
    _drawBowl(canvas, camera, viewport);
    canvas.drawRect(viewport, _paint..shader = _vignette);
    _paint.shader = null;
    canvas.restore();
  }

  void _drawBowl(Canvas canvas, _Perspective camera, Rect viewport) {
    _visibleFaces.clear();
    for (final face in _faces) {
      final middle = camera.view(face.center);
      final far = middle.depth + face.radius;
      if (far < _Perspective.near ||
          middle.x.abs() - face.radius >
              far * viewport.width * .5 / camera.lens ||
          middle.y - face.radius > far * viewport.height * .47 / camera.lens ||
          -middle.y - face.radius > far * viewport.height * .53 / camera.lens) {
        continue;
      }
      _visibleFaces.add((face, middle.depth));
    }
    _visibleFaces.sort((a, b) => b.$2.compareTo(a.$2));
    final seatColor = _light(const Color(0xFFB2C5BD), const Color(0xFF8FA7A4));
    for (final (face, _) in _visibleFaces) {
      _polygon(canvas, camera, face.vertices, face.color);
      _paint.color = seatColor;
      for (final vertex in face.seats) {
        final point = camera.view(vertex);
        if (!point.visible) continue;
        final screen = camera.screen(point);
        if (!viewport.contains(screen)) continue;
        final size = (camera.lens / point.depth * 1.3).clamp(.45, 4.0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: screen, width: size * 1.48, height: size),
            Radius.circular(size * .32),
          ),
          _paint,
        );
      }
    }
  }

  void _polygon(
    Canvas canvas,
    _Perspective camera,
    List<_Vertex> vertices,
    Color color,
  ) {
    _clip.clear();
    var previous = camera.view(vertices.last);
    for (final vertex in vertices) {
      final current = camera.view(vertex);
      if (current.visible != previous.visible) {
        _clip.add(_ViewPoint.crossing(previous, current));
      }
      if (current.visible) _clip.add(current);
      previous = current;
    }
    if (_clip.length < 3) return;
    _path.reset();
    final first = camera.screen(_clip.first);
    _path.moveTo(first.dx, first.dy);
    for (var i = 1; i < _clip.length; i++) {
      final point = camera.screen(_clip[i]);
      _path.lineTo(point.dx, point.dy);
    }
    _path.close();
    canvas.drawPath(_path, _paint..color = color);
  }

  void _segment(
    Canvas canvas,
    _Perspective camera,
    _Vertex a,
    _Vertex b,
    Color color,
    double width,
  ) {
    final start = camera.view(a);
    final end = camera.view(b);
    if (!start.visible && !end.visible) return;
    final clip = start.visible == end.visible
        ? null
        : _ViewPoint.crossing(start, end);
    canvas.drawLine(
      camera.screen(start.visible ? start : clip!),
      camera.screen(end.visible ? end : clip!),
      _paint
        ..color = color
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(covariant SeatViewPainter oldDelegate) =>
      oldDelegate.seat != seat ||
      oldDelegate.yaw != yaw ||
      oldDelegate.day != day;
}

class _Face {
  _Face(this.vertices, this.color, this.seats) {
    final a = vertices.first;
    final c = vertices[2];
    center = ((a.$1 + c.$1) / 2, (a.$2 + c.$2) / 2);
    radius = vertices.fold<double>(0, (farthest, point) {
      final height = point.$2 - center.$2;
      final distance = math.sqrt(
        (point.$1 - center.$1).distanceSquared + height * height,
      );
      return math.max(farthest, distance);
    });
  }

  final List<_Vertex> vertices;
  final Color color;
  final List<_Vertex> seats;
  late final _Vertex center;
  late final double radius;
}

class _Perspective {
  _Perspective(this.origin, this.eye, double angle, double pitch, this.size)
    : forward = Offset(math.cos(angle), math.sin(angle)),
      sinPitch = math.sin(pitch),
      cosPitch = math.cos(pitch);

  static const near = 5.5;
  final Offset origin;
  final double eye;
  final Size size;
  final Offset forward;
  final double sinPitch;
  final double cosPitch;

  _ViewPoint view(_Vertex vertex) {
    final (point, height) = vertex;
    final delta = point - origin;
    final forwardDepth = delta.dx * forward.dx + delta.dy * forward.dy;
    final across = -delta.dx * forward.dy + delta.dy * forward.dx;
    final rise = height - eye;
    return _ViewPoint(
      across,
      forwardDepth * sinPitch + rise * cosPitch,
      forwardDepth * cosPitch - rise * sinPitch,
    );
  }

  double get lens => size.width * .66;

  Offset screen(_ViewPoint point) {
    final scale = lens / point.depth;
    return Offset(
      size.width * .5 + point.x * scale,
      size.height * .47 - point.y * scale,
    );
  }
}

class _ViewPoint {
  const _ViewPoint(this.x, this.y, this.depth);

  final double x;
  final double y;
  final double depth;

  bool get visible => depth >= _Perspective.near;

  static _ViewPoint crossing(_ViewPoint a, _ViewPoint b) {
    final t = (_Perspective.near - a.depth) / (b.depth - a.depth);
    return _ViewPoint(
      ui.lerpDouble(a.x, b.x, t)!,
      ui.lerpDouble(a.y, b.y, t)!,
      _Perspective.near,
    );
  }
}
