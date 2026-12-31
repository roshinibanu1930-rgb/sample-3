import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const primaryPurple = Color(0xFF6D4AFF);
  static const softLavender = Color(0xFFEDE7FF);
  static const softPink = Color(0xFFFDE8F1);
  static const softMint = Color(0xFFE5F7F0);
  static const softButter = Color(0xFFFFF4DC);
  static const softSky = Color(0xFFE8F2FF);
  static const surfaceWhite = Color(0xFFFFFFFF);
  static const backgroundTint = Color(0xFFF8F6FF);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryPurple,
          primary: primaryPurple,
          secondary: const Color(0xFF9C7CFF),
          tertiary: const Color(0xFFFF8FB1),
          surface: surfaceWhite,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: backgroundTint,
        cardTheme: const CardThemeData(
          color: surfaceWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: surfaceWhite,
          indicatorColor: softLavender,
          height: 72,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceWhite,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryPurple,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF14111F),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
      );
}
