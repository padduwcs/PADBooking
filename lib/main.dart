import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'stadium/presentation/stadium_screen.dart';
import 'stadium/rendering/stadium_palette.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Be Vietnam Pro'], license);
  });
  runApp(const StadiumBookingApp());
}

class StadiumBookingApp extends StatelessWidget {
  const StadiumBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    const colors = ColorScheme.light(
      primary: StadiumPalette.accent,
      onPrimary: Colors.white,
      secondary: StadiumPalette.dark,
      surface: StadiumPalette.paper,
      onSurface: StadiumPalette.ink,
      onSurfaceVariant: StadiumPalette.muted,
      outline: StadiumPalette.bronze,
      outlineVariant: StadiumPalette.border,
      surfaceContainerHighest: StadiumPalette.map,
    );
    return MaterialApp(
      title: 'PADBooking',
      debugShowCheckedModeBanner: false,
      restorationScopeId: 'stadium-booking',
      theme: ThemeData(
        colorScheme: colors,
        fontFamily: 'Be Vietnam Pro',
        scaffoldBackgroundColor: StadiumPalette.background,
        dividerColor: StadiumPalette.border,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: StadiumPalette.paper,
          surfaceTintColor: Colors.transparent,
          dragHandleColor: StadiumPalette.bronze,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: StadiumPalette.paper,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
      home: const StadiumScreen(),
    );
  }
}
