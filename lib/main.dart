import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'stadium/data/mock_stadium.dart';
import 'stadium/presentation/stadium_canvas.dart';
import 'stadium/presentation/stadium_intro.dart';
import 'stadium/presentation/stadium_screen.dart';
import 'stadium/rendering/stadium_palette.dart';
import 'stadium/state/camera_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Be Vietnam Pro'], license);
    final loraLicense = await rootBundle.loadString(
      'assets/fonts/Lora-OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Lora'], loraLicense);
    final displayLicense = await rootBundle.loadString(
      'assets/fonts/CormorantGaramond-OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Cormorant Garamond'], displayLicense);
  });
  runApp(const StadiumBookingApp());
}

class StadiumBookingApp extends StatelessWidget {
  const StadiumBookingApp({super.key, this.showIntro = true});

  final bool showIntro;

  @override
  Widget build(BuildContext context) => RootRestorationScope(
    restorationId: 'padbooking',
    child: _ThemedApp(showIntro: showIntro),
  );
}

class _ThemedApp extends StatefulWidget {
  const _ThemedApp({required this.showIntro});

  final bool showIntro;

  @override
  State<_ThemedApp> createState() => _ThemedAppState();
}

enum _IntroMode { launch, replay }

class _ThemedAppState extends State<_ThemedApp>
    with RestorationMixin, SingleTickerProviderStateMixin {
  final _night = RestorableBool(true);
  final _mapKey = GlobalKey<StadiumCanvasState>();
  final _bookingTitleKey = GlobalKey();
  final _bookingBrandKey = GlobalKey();
  final _introCamera = StadiumIntroCamera();
  late final _stadium = createMockStadium();
  late _IntroMode? _intro = widget.showIntro ? _IntroMode.launch : null;
  late final AnimationController _introTransition;

  bool get _showIntro => _intro != null;

  @override
  void initState() {
    super.initState();
    _introTransition =
        AnimationController(
          vsync: this,
          value: _showIntro ? 1 : 0,
          duration: const Duration(milliseconds: 880),
          reverseDuration: const Duration(milliseconds: 1080),
        )..addStatusListener((status) {
          if (status == AnimationStatus.dismissed) _finishIntro();
        });
  }

  void _openIntro(BuildContext context) {
    if (_showIntro) return;
    setState(() => _intro = _IntroMode.replay);
    if (MediaQuery.disableAnimationsOf(context)) {
      _introTransition.value = 1;
    } else {
      unawaited(_introTransition.forward());
    }
  }

  void _enterStadium(BuildContext context) {
    if (!_showIntro || _introTransition.status == AnimationStatus.reverse) {
      return;
    }
    if (_introTransition.value == 0 ||
        MediaQuery.disableAnimationsOf(context)) {
      _introTransition.value = 0;
      _finishIntro();
    } else {
      unawaited(_introTransition.reverse());
    }
  }

  void _finishIntro() {
    if (!_showIntro) return;
    setState(() => _intro = null);
  }

  @override
  String get restorationId => 'appearance';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_night, 'night');
  }

  @override
  void dispose() {
    _introTransition.dispose();
    _introCamera.dispose();
    _night.dispose();
    super.dispose();
  }

  static const _dayColors = ColorScheme.light(
    primary: StadiumPalette.accent,
    onPrimary: Colors.white,
    primaryContainer: StadiumPalette.accentWash,
    onPrimaryContainer: StadiumPalette.ink,
    secondary: StadiumPalette.dark,
    surface: StadiumPalette.paper,
    onSurface: StadiumPalette.ink,
    onSurfaceVariant: StadiumPalette.muted,
    outline: StadiumPalette.bronze,
    outlineVariant: StadiumPalette.border,
    surfaceContainerHighest: StadiumPalette.map,
  );
  static const _nightColors = ColorScheme.dark(
    primary: StadiumPalette.light,
    onPrimary: StadiumPalette.dark,
    primaryContainer: Color(0xFF57472D),
    onPrimaryContainer: StadiumPalette.onDark,
    secondary: StadiumPalette.gold,
    surface: StadiumPalette.forestPanel,
    onSurface: Color(0xFFF5F1E7),
    onSurfaceVariant: Color(0xFFB8C7BB),
    outline: Color(0xFF897B65),
    outlineVariant: StadiumPalette.giltOutline,
    surfaceContainerHighest: StadiumPalette.forestLight,
  );

  static final _dayTheme = _theme(_dayColors);
  static final _nightTheme = _theme(_nightColors);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _night,
    builder: (context, _) => MaterialApp(
      title: 'PADBooking',
      debugShowCheckedModeBanner: false,
      restorationScopeId: 'stadium-booking',
      theme: _dayTheme,
      darkTheme: _nightTheme,
      themeMode: _night.value ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      home: Builder(
        builder: (context) => PopScope(
          canPop: _intro != _IntroMode.replay,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _intro == _IntroMode.replay) _enterStadium(context);
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                excluding: _showIntro,
                child: ExcludeFocus(
                  excluding: _showIntro,
                  child: IgnorePointer(
                    ignoring: _showIntro,
                    child: StadiumScreen(
                      stadium: _stadium,
                      canvasKey: _mapKey,
                      titleAnchor: _bookingTitleKey,
                      brandAnchor: _bookingBrandKey,
                      showIdentity: !_showIntro,
                      onToggleAppearance: () => _night.value = !_night.value,
                      onOpenIntro: () => _openIntro(context),
                    ),
                  ),
                ),
              ),
              if (_showIntro)
                StadiumIntro(
                  progress: _introTransition,
                  camera: _introCamera,
                  stadium: _stadium,
                  mapKey: _mapKey,
                  bookingTitleAnchor: _bookingTitleKey,
                  bookingBrandAnchor: _bookingBrandKey,
                  onEnter: () => _enterStadium(context),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  static ThemeData _theme(ColorScheme colors) => ThemeData(
    colorScheme: colors,
    fontFamily: 'Be Vietnam Pro',
    scaffoldBackgroundColor: colors.brightness == Brightness.dark
        ? StadiumPalette.forest
        : StadiumPalette.background,
    dividerColor: colors.outlineVariant,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: colors.outline,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
  );
}
