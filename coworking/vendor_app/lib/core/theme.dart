import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF181B2E);
const muted = Color(0xFF6B7090);
const canvas = Color(0xFFF4F5FA);
const brand = Color(0xFF5B6CFF);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: brand).copyWith(
    primary: brand,
    onSurface: ink,
    surface: Colors.white,
    surfaceContainerHighest: const Color(0xFFE9EBF5),
    outlineVariant: const Color(0xFFC9CDE3),
  );
  const radius = BorderRadius.all(Radius.circular(16));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: canvas,
    textTheme: Typography.blackMountainView.apply(bodyColor: ink, displayColor: ink).copyWith(
          headlineMedium: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.8, color: ink),
          headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: ink),
          titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: ink),
          titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ink),
          bodyMedium: const TextStyle(fontSize: 14, height: 1.45, color: ink),
          bodySmall: const TextStyle(fontSize: 12.5, color: muted),
        ),
    appBarTheme: const AppBarTheme(backgroundColor: canvas, surfaceTintColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      focusedBorder: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: brand, width: 2)),
      errorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error, width: 2)),
      hintStyle: const TextStyle(color: muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: brand,
      disabledColor: const Color(0xFFE9EBF5),
      side: BorderSide.none,
      showCheckmark: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600, color: ink),
      secondaryLabelStyle: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: radius)),
  );
}
