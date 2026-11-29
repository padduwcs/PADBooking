import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/stadium.dart';
import '../rendering/stadium_intro_painter.dart';
import '../rendering/stadium_palette.dart';
import '../rendering/venue_backdrop.dart';
import '../state/camera_controller.dart';
import 'brand_header.dart';
import 'stadium_canvas.dart';
import 'stadium_title.dart';

class StadiumIntro extends StatefulWidget {
  const StadiumIntro({
    super.key,
    required this.progress,
    required this.camera,
    required this.stadium,
    required this.mapKey,
    required this.bookingTitleAnchor,
    required this.bookingBrandAnchor,
    required this.onEnter,
  });

  static const artworkKey = Key('stadium-intro-artwork');
  static const backdropKey = Key('stadium-intro-backdrop');
  static const interactionKey = Key('stadium-intro-interaction');
  static const titleFlightKey = Key('stadium-intro-title-flight');
  static const brandFlightKey = Key('stadium-intro-brand-flight');
  final Animation<double> progress;
  final StadiumIntroCamera camera;
  final Stadium stadium;
  final GlobalKey<StadiumCanvasState> mapKey;
  final GlobalKey bookingTitleAnchor;
  final GlobalKey bookingBrandAnchor;
  final VoidCallback onEnter;

  @override
  State<StadiumIntro> createState() => _StadiumIntroState();
}

class _StadiumIntroState extends State<StadiumIntro> {
  final _scene = GlobalKey();
  final _stage = GlobalKey();
  final _title = GlobalKey();
  final _brand = GlobalKey();
  final _painters = <bool, StadiumIntroPainter>{};

  Rect? _boundsOf(BuildContext? context) {
    final scene = _scene.currentContext?.findRenderObject();
    final box = context?.findRenderObject();
    if (scene is! RenderBox ||
        box is! RenderBox ||
        !scene.attached ||
        !box.attached ||
        !box.hasSize) {
      return null;
    }
    return MatrixUtils.transformRect(
      box.getTransformTo(scene),
      Offset.zero & box.size,
    );
  }

  StadiumMapView? _mapView() {
    final viewport = _boundsOf(widget.mapKey.currentContext);
    final camera = widget.mapKey.currentState?.camera;
    if (viewport == null || camera == null || camera.viewport.isEmpty) {
      return null;
    }
    return (viewport: viewport, camera: camera);
  }

  void _drag(Offset delta) {
    if (widget.progress.status == AnimationStatus.completed) {
      widget.camera.drag(delta);
    }
  }

  @override
  void dispose() {
    for (final painter in _painters.values) {
      painter.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = theme.brightness == Brightness.light;
    final painter = _painters.putIfAbsent(
      day,
      () => StadiumIntroPainter(
        progress: widget.progress,
        camera: widget.camera,
        stadium: widget.stadium,
        day: day,
        resolveStage: () => _boundsOf(_stage.currentContext),
        resolveMap: _mapView,
      ),
    );
    final sceneOpacity = widget.progress.drive(
      CurveTween(
        curve: const Interval(
          0,
          StadiumIntroPainter.handoff,
          curve: Curves.easeInOut,
        ),
      ),
    );
    final copyOpacity = widget.progress.drive(
      CurveTween(curve: const Interval(.48, 1, curve: Curves.easeOutCubic)),
    );
    Widget copy(Widget child) =>
        FadeTransition(opacity: copyOpacity, child: child);

    final action = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: day
              ? const [Color(0xFFAB5428), Color(0xFF803717)]
              : const [
                  Color(0xFFFFDB95),
                  Color(0xFFF4C77C),
                  Color(0xFFE5AA59),
                  Color(0xFFF5C16C),
                ],
          stops: day ? null : const [0, .38, .87, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: (day ? StadiumPalette.bronze : StadiumPalette.gold)
                .withValues(alpha: day ? .21 : .31),
            blurRadius: 29,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: widget.onEnter,
        style: FilledButton.styleFrom(
          minimumSize: const Size(230, 56),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          backgroundColor: Colors.transparent,
          foregroundColor: theme.colorScheme.onPrimary,
          elevation: 0,
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          shape: StadiumBorder(
            side: BorderSide(
              color: (day ? StadiumPalette.accent : StadiumPalette.light)
                  .withValues(alpha: .75),
            ),
          ),
        ),
        child: const Text('Chọn chỗ ngồi', textAlign: TextAlign.center),
      ),
    );
    final stage = SizedBox.expand(
      key: _stage,
      child: Semantics(
        image: true,
        label: 'Mô hình 3D sân vận động Trống Đồng',
        customSemanticsActions: {
          const CustomSemanticsAction(label: 'Xoay trái'): () =>
              _drag(const Offset(-36, 0)),
          const CustomSemanticsAction(label: 'Xoay phải'): () =>
              _drag(const Offset(36, 0)),
          const CustomSemanticsAction(label: 'Nhìn từ cao hơn'): () =>
              _drag(const Offset(0, 32)),
          const CustomSemanticsAction(label: 'Nhìn từ thấp hơn'): () =>
              _drag(const Offset(0, -32)),
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: GestureDetector(
            key: StadiumIntro.interactionKey,
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onPanUpdate: (details) => _drag(details.delta),
          ),
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (day ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: day
                ? Brightness.dark
                : Brightness.light,
            systemNavigationBarContrastEnforced: false,
          ),
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          key: _scene,
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: sceneOpacity,
              child: const VenueBackdrop(
                key: StadiumIntro.backdropKey,
                intro: true,
              ),
            ),
            IgnorePointer(
              child: FadeTransition(
                opacity: sceneOpacity,
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: StadiumIntro.artworkKey,
                    painter: painter,
                    isComplex: true,
                  ),
                ),
              ),
            ),
            SafeArea(
              minimum: const EdgeInsets.only(top: 12, bottom: 20),
              child: LayoutBuilder(
                builder: (context, space) {
                  final wide = space.maxWidth > space.maxHeight;
                  final brand = BrandLockup(
                    featured: !wide,
                    anchor: _brand,
                    visible: false,
                  );
                  if (wide) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Transform.translate(
                                    offset: const Offset(0, -4),
                                    child: brand,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 11),
                                  child: StadiumTitle(
                                    nameSize: 36,
                                    anchor: _title,
                                    visible: false,
                                  ),
                                ),
                              ),
                              const Spacer(),
                            ],
                          ),
                          Expanded(child: stage),
                          copy(action),
                        ],
                      ),
                    );
                  }
                  final compact = space.maxHeight < 585;
                  return Padding(
                    padding: EdgeInsets.only(
                      top: compact ? 6 : space.maxHeight * .045,
                      bottom: compact ? 16 : space.maxHeight * .167,
                    ),
                    child: Column(
                      children: [
                        brand,
                        SizedBox(height: compact ? 23 : space.maxHeight * .068),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: StadiumTitle(
                            nameSize: compact ? 44 : 61,
                            anchor: _title,
                            visible: false,
                          ),
                        ),
                        Expanded(child: stage),
                        SizedBox(height: compact ? 5 : 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: copy(action),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            _HeaderFlight(
              key: StadiumIntro.titleFlightKey,
              progress: widget.progress,
              introBounds: () => _boundsOf(_title.currentContext),
              bookingBounds: () =>
                  _boundsOf(widget.bookingTitleAnchor.currentContext),
              child: const StadiumTitle(nameSize: 61),
            ),
            _HeaderFlight(
              key: StadiumIntro.brandFlightKey,
              progress: widget.progress,
              curve: const Interval(.12, 1, curve: Curves.easeInOutCubic),
              introBounds: () => _boundsOf(_brand.currentContext),
              bookingBounds: () =>
                  _boundsOf(widget.bookingBrandAnchor.currentContext),
              child: const BrandLockup(featured: true),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints the same element at the two measured anchors during the transition.
class _HeaderFlight extends StatelessWidget {
  const _HeaderFlight({
    super.key,
    required this.progress,
    required this.introBounds,
    required this.bookingBounds,
    required this.child,
    this.curve = Curves.easeInOutCubic,
  });

  final Animation<double> progress;
  final Curve curve;
  final Rect? Function() introBounds;
  final Rect? Function() bookingBounds;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Flow(
        delegate: _HeaderFlightDelegate(
          progress,
          curve,
          introBounds,
          bookingBounds,
        ),
        children: [child],
      ),
    ),
  );
}

class _HeaderFlightDelegate extends FlowDelegate {
  _HeaderFlightDelegate(
    this.progress,
    this.curve,
    this.introBounds,
    this.bookingBounds,
  ) : super(repaint: progress);

  final Animation<double> progress;
  final Curve curve;
  final Rect? Function() introBounds;
  final Rect? Function() bookingBounds;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  void paintChildren(FlowPaintingContext context) {
    final intro = introBounds();
    final booking = bookingBounds();
    final element = context.getChildSize(0);
    if (intro == null ||
        booking == null ||
        element == null ||
        element.isEmpty) {
      return;
    }
    final bounds = Rect.lerp(booking, intro, curve.transform(progress.value))!;
    final transform = Matrix4.diagonal3Values(
      bounds.width / element.width,
      bounds.height / element.height,
      1,
    )..setTranslationRaw(bounds.left, bounds.top, 0);
    context.paintChild(0, transform: transform);
  }

  @override
  bool shouldRepaint(covariant _HeaderFlightDelegate oldDelegate) => true;
}
