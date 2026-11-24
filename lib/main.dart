import 'package:material_ui/material_ui.dart';

import 'stadium/presentation/stadium_screen.dart';
import 'stadium/rendering/stadium_palette.dart';

void main() => runApp(const StadiumBookingApp());

class StadiumBookingApp extends StatelessWidget {
  const StadiumBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stadium Booking',
      debugShowCheckedModeBanner: false,
      restorationScopeId: 'stadium-booking',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: StadiumPalette.blue,
          primary: StadiumPalette.blue,
        ),
        scaffoldBackgroundColor: StadiumPalette.background,
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: StadiumPalette.ink,
          displayColor: StadiumPalette.ink,
        ),
      ),
      home: const StadiumScreen(),
    );
  }
}
