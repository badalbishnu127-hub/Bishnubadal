import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFF130A1F);
  static const card = Color(0xFF21142F);
  static const card2 = Color(0xFF2A1D3D);
  static const sos = Color(0xFFE5194D);
  static const sosDeep = Color(0xFF9E0F35);
  static const pink = Color(0xFFF9A8D4);
  static const ok = Color(0xFF22C55E);
  static const warn = Color(0xFFF59E0B);
  static const text2 = Color(0xFFB9A9CC);
}

ThemeData gpvcTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.sos,
      brightness: Brightness.dark,
      surface: C.bg,
    ),
    scaffoldBackgroundColor: C.bg,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(backgroundColor: C.bg, elevation: 0, centerTitle: false),
    cardTheme: CardThemeData(
      color: C.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.card2,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: C.card),
  );
}
