import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'stadium/presentation/stadium_screen.dart';
import 'stadium/rendering/stadium_palette.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Be Vietnam Pro'], license);
    final loraLicense = await rootBundle.loadString(
      'assets/fonts/Lora-OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Lora'], loraLicense);
  });
  runApp(const StadiumBookingApp());
}

class StadiumBookingApp extends StatelessWidget {
  const StadiumBookingApp({super.key});

  @override
  Widget build(BuildContext context) => const RootRestorationScope(
    restorationId: 'padbooking',
    child: _ThemedApp(),
  );
}

class _ThemedApp extends StatefulWidget {
  const _ThemedApp();

  @override
  State<_ThemedApp> createState() => _ThemedAppState();
}

class _ThemedAppState extends State<_ThemedApp> with RestorationMixin {
  final _night = RestorableBool(true);

  @override
  String get restorationId => 'appearance';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_night, 'night');
  }

  @override
  void dispose() {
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
    primaryContainer: Color(0xFF4C3728),
    onPrimaryContainer: StadiumPalette.onDark,
    secondary: StadiumPalette.gold,
    surface: Color(0xFF1B2521),
    onSurface: Color(0xFFF5F1E7),
    onSurfaceVariant: Color(0xFFB8C7BB),
    outline: Color(0xFF897B65),
    outlineVariant: Color(0xFF3E4B41),
    surfaceContainerHighest: Color(0xFF29362F),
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
      home: StadiumScreen(
        onToggleAppearance: () => _night.value = !_night.value,
      ),
    ),
  );

  static ThemeData _theme(ColorScheme colors) => ThemeData(
    colorScheme: colors,
    fontFamily: 'Be Vietnam Pro',
    scaffoldBackgroundColor: colors.brightness == Brightness.dark
        ? const Color(0xFF111A17)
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
