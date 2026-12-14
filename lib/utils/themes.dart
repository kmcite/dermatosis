import 'package:flutter/material.dart';

/// Material 3 themes for the app.
///
/// Brand: deep purple primary with a warm orange secondary, on a soft
/// cream surface. [ColorScheme.fromSeed] derives the full tonal palette;
/// dark mode reuses the same seed so both modes stay in family.
final lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF6D28D9),
    brightness: Brightness.light,
    secondary: const Color(0xFFF97316),
  ).copyWith(
    surface: const Color(0xFFFFFBF8),
    surfaceContainerLowest: const Color(0xFFFFFFFF),
  ),
  scaffoldBackgroundColor: const Color(0xFFFFFBF8),
  brightness: Brightness.light,
  appBarTheme: const AppBarTheme(
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  ),
);

final darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF8B5CF6),
    brightness: Brightness.dark,
    secondary: const Color(0xFFFB923C),
  ).copyWith(
    surface: const Color(0xFF171225),
    surfaceContainerLowest: const Color(0xFF120D1E),
  ),
  scaffoldBackgroundColor: const Color(0xFF171225),
  brightness: Brightness.dark,
  appBarTheme: const AppBarTheme(
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
  ),
);
