import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_theme.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light(BrutalTheme brutal) => _build(brutal, Brightness.light);
  static ThemeData dark(BrutalTheme brutal) => _build(brutal, Brightness.dark);

  static ThemeData _build(BrutalTheme brutal, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: brutal.accent,
      onPrimary: _onColor(brutal.accent),
      secondary: brutal.accent,
      onSecondary: _onColor(brutal.accent),
      error: const Color(0xFFFF5C5C),
      onError: Colors.white,
      surface: brutal.surface,
      onSurface: brutal.ink,
    );

    final baseFamily = brutal.fontFamily;
    final bodyFamily = baseFamily == 'Archivo Black' ? 'Space Grotesk' : baseFamily;

    final textTheme = TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Archivo Black',
        fontSize: 32,
        color: brutal.ink,
        height: 1.1,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Archivo Black',
        fontSize: 28,
        color: brutal.ink,
        height: 1.1,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Space Grotesk',
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: brutal.ink,
        height: 1.15,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Space Grotesk',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: brutal.ink,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Space Grotesk',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: brutal.ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 16,
        color: brutal.ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        color: brutal.ink,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 13,
        color: brutal.ink,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Space Grotesk',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: brutal.ink,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Space Mono',
        fontSize: 12,
        color: brutal.ink,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Space Mono',
        fontSize: 12,
        color: brutal.ink,
      ),
    );

    return ThemeData(
      useMaterial3: false,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: brutal.background,
      canvasColor: brutal.background,
      cardColor: brutal.surface,
      dividerColor: brutal.ink,
      fontFamily: bodyFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: [brutal],
      appBarTheme: AppBarTheme(
        backgroundColor: brutal.surface,
        foregroundColor: brutal.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        iconTheme: IconThemeData(color: brutal.ink),
      ),
      iconTheme: IconThemeData(color: brutal.ink),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: brutal.surface,
        modalBackgroundColor: brutal.surface,
        shape: RoundedRectangleBorder(
          side: brutal.borderSide,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(brutal.radius),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: brutal.surface,
        shape: RoundedRectangleBorder(
          side: brutal.borderSide,
          borderRadius: brutal.borderRadius,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brutal.ink,
        contentTextStyle: TextStyle(
          fontFamily: 'Space Grotesk',
          fontSize: 15,
          color: brutal.background,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: brutal.background, width: 1),
          borderRadius: brutal.borderRadius,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brutal.surface,
        border: OutlineInputBorder(
          borderSide: brutal.borderSide,
          borderRadius: brutal.borderRadius,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: brutal.borderSide,
          borderRadius: brutal.borderRadius,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: brutal.ink, width: brutal.borderWidth),
          borderRadius: brutal.borderRadius,
        ),
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: brutal.ink.withValues(alpha: 0.6),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(brutal.ink),
        trackOutlineWidth: WidgetStateProperty.all(brutal.borderWidth),
      ),
    );
  }

  static Color _onColor(Color color) {
    return color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  static BrutalTheme defaultLight() => BrutalTheme.light();
  static BrutalTheme defaultDark() => BrutalTheme.dark();
}
