import 'package:flutter/material.dart';

class BrutalTokens {
  BrutalTokens._();

  // Light base
  static const Color lightBackground = Color(0xFFFFFDF5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightInk = Color(0xFF000000);

  // Dark base
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkInk = Color(0xFFF5F5F5);

  // Palette
  static const Color yellow = Color(0xFFFFD93D);
  static const Color pink = Color(0xFFFF6B9D);
  static const Color lime = Color(0xFFA3E635);
  static const Color blue = Color(0xFF4D96FF);
  static const Color orange = Color(0xFFFF9F1C);
  static const Color purple = Color(0xFFB388FF);

  static const List<Color> palette = [
    yellow,
    pink,
    lime,
    blue,
    orange,
    purple,
  ];

  // Defaults
  static const Color defaultAccent = yellow;
  static const double defaultBorderWidth = 3;
  static const double defaultShadowOffset = 4;
  static const double defaultRadius = 0;
  static const String defaultFontFamily = 'Space Grotesk';

  static const List<String> fontFamilies = [
    'Space Grotesk',
    'Archivo Black',
    'Space Mono',
  ];
}
