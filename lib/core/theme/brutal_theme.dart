import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_tokens.dart';

@immutable
class BrutalTheme extends ThemeExtension<BrutalTheme> {
  const BrutalTheme({
    required this.accent,
    required this.borderWidth,
    required this.shadowOffset,
    required this.radius,
    required this.fontFamily,
    required this.ink,
    required this.background,
    required this.surface,
  });

  factory BrutalTheme.light({
    Color accent = BrutalTokens.defaultAccent,
    double borderWidth = BrutalTokens.defaultBorderWidth,
    double shadowOffset = BrutalTokens.defaultShadowOffset,
    double radius = BrutalTokens.defaultRadius,
    String fontFamily = BrutalTokens.defaultFontFamily,
  }) {
    return BrutalTheme(
      accent: accent,
      borderWidth: borderWidth,
      shadowOffset: shadowOffset,
      radius: radius,
      fontFamily: fontFamily,
      ink: BrutalTokens.lightInk,
      background: BrutalTokens.lightBackground,
      surface: BrutalTokens.lightSurface,
    );
  }

  factory BrutalTheme.dark({
    Color accent = BrutalTokens.defaultAccent,
    double borderWidth = BrutalTokens.defaultBorderWidth,
    double shadowOffset = BrutalTokens.defaultShadowOffset,
    double radius = BrutalTokens.defaultRadius,
    String fontFamily = BrutalTokens.defaultFontFamily,
  }) {
    return BrutalTheme(
      accent: accent,
      borderWidth: borderWidth,
      shadowOffset: shadowOffset,
      radius: radius,
      fontFamily: fontFamily,
      ink: BrutalTokens.darkInk,
      background: BrutalTokens.darkBackground,
      surface: BrutalTokens.darkSurface,
    );
  }

  final Color accent;
  final double borderWidth;
  final double shadowOffset;
  final double radius;
  final String fontFamily;
  final Color ink;
  final Color background;
  final Color surface;

  static BrutalTheme of(BuildContext context) {
    return Theme.of(context).extension<BrutalTheme>()!;
  }

  BorderSide get borderSide => BorderSide(color: ink, width: borderWidth);

  Border get border => Border.fromBorderSide(borderSide);

  BorderRadius get borderRadius => BorderRadius.circular(radius);

  List<BoxShadow> shadow([double? offset]) {
    final o = offset ?? shadowOffset;
    if (o <= 0) return const [];
    return [
      BoxShadow(
        color: ink,
        offset: Offset(o, o),
        blurRadius: 0,
      ),
    ];
  }

  BoxDecoration boxDecoration({
    Color? color,
    double? shadowOffsetOverride,
  }) {
    return BoxDecoration(
      color: color ?? surface,
      border: border,
      borderRadius: borderRadius,
      boxShadow: shadow(shadowOffsetOverride),
    );
  }

  @override
  BrutalTheme copyWith({
    Color? accent,
    double? borderWidth,
    double? shadowOffset,
    double? radius,
    String? fontFamily,
    Color? ink,
    Color? background,
    Color? surface,
  }) {
    return BrutalTheme(
      accent: accent ?? this.accent,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      radius: radius ?? this.radius,
      fontFamily: fontFamily ?? this.fontFamily,
      ink: ink ?? this.ink,
      background: background ?? this.background,
      surface: surface ?? this.surface,
    );
  }

  @override
  BrutalTheme lerp(ThemeExtension<BrutalTheme>? other, double t) {
    if (other is! BrutalTheme) return this;
    return BrutalTheme(
      accent: Color.lerp(accent, other.accent, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      shadowOffset: lerpDouble(shadowOffset, other.shadowOffset, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
      fontFamily: t < 0.5 ? fontFamily : other.fontFamily,
      ink: Color.lerp(ink, other.ink, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
    );
  }
}
