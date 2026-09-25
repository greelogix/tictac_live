import 'package:flutter/material.dart';

class AppTheme {
  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF6200EE),
    scaffoldBackgroundColor: const Color(0xFF0F0F1A),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFBB86FC),
      secondary: Color(0xFF03DAC6),
      surface: Color(0xFF1E1E2C),
      error: Color(0xFFCF6679),
    ),
    // Bundled Outfit — required for YouTube Playables CSP (no remote font fetch).
    fontFamily: 'Outfit',
    textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Outfit'),
    cardTheme: CardThemeData(
      color: const Color(0xFF1E1E2C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
    ),
  );
}

