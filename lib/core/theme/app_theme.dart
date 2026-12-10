import 'package:flutter/material.dart';

const appInk = Color(0xFF172B4D);
const appMuted = Color(0xFF718096);
const appGreen = Color(0xFF168A66);
const appRed = Color(0xFFD04B53);
const appCanvas = Color(0xFFF4F7FA);
const eyebrowTextStyle = TextStyle(
  color: appMuted,
  fontSize: 10,
  letterSpacing: 1.3,
  fontWeight: FontWeight.w800,
);

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: appCanvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF087F73),
      primary: const Color(0xFF087F73),
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: appInk,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: appCanvas,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
