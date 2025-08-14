import 'package:flutter/material.dart';

class MyThemes {
  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      background: Color(0xFF01152e),
      surface: Color(0xFF012a4a),
      primary: Color(0xFFFF6D5E), // Accent color (e.g., icons, buttons)
      secondary: Color(0xFF555e64),
      onBackground: Colors.white, // Text color
      onSurface: Colors.white70,
    ),
    scaffoldBackgroundColor: Color(0xFF01152e),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF01152e),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: Color(0xFF01152e),
    ),
  );

  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      background: Color(0xFFF2F2F2),
      surface: Color(0xFFFFFFFF),
      primary: Color(0xFFFF6D5E),
      secondary: Color(0xFF01152e),
      onBackground: Colors.black,
      onSurface: Colors.black87,
    ),
    scaffoldBackgroundColor: Color(0xFFF2F2F2),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF2F2F2),
      foregroundColor: Colors.black,
      elevation: 0,
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: Color(0xFFF2F2F2),
    ),
  );
}
