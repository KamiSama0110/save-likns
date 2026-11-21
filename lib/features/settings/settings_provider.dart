import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:save_links/core/theme/brutal_tokens.dart';

enum HomeViewMode { list, grid }

enum SortMode { newest, oldest, title, network }

class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.accentColorValue,
    required this.borderWidth,
    required this.shadowOffset,
    required this.radius,
    required this.fontFamily,
    required this.defaultView,
    required this.defaultSort,
  });

  factory SettingsState.defaults() {
    return SettingsState(
      themeMode: ThemeMode.system,
      accentColorValue: BrutalTokens.defaultAccent.toARGB32(),
      borderWidth: BrutalTokens.defaultBorderWidth,
      shadowOffset: BrutalTokens.defaultShadowOffset,
      radius: BrutalTokens.defaultRadius,
      fontFamily: BrutalTokens.defaultFontFamily,
      defaultView: HomeViewMode.list,
      defaultSort: SortMode.newest,
    );
  }

  final ThemeMode themeMode;
  final int accentColorValue;
  final double borderWidth;
  final double shadowOffset;
  final double radius;
  final String fontFamily;
  final HomeViewMode defaultView;
  final SortMode defaultSort;

  SettingsState copyWith({
    ThemeMode? themeMode,
    int? accentColorValue,
    double? borderWidth,
    double? shadowOffset,
    double? radius,
    String? fontFamily,
    HomeViewMode? defaultView,
    SortMode? defaultSort,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      radius: radius ?? this.radius,
      fontFamily: fontFamily ?? this.fontFamily,
      defaultView: defaultView ?? this.defaultView,
      defaultSort: defaultSort ?? this.defaultSort,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

class SettingsNotifier extends Notifier<SettingsState> {
  static const _themeMode = 'themeMode';
  static const _accentColor = 'accentColor';
  static const _borderWidth = 'borderWidth';
  static const _shadowOffset = 'shadowOffset';
  static const _radius = 'radius';
  static const _fontFamily = 'fontFamily';
  static const _defaultView = 'defaultView';
  static const _defaultSort = 'defaultSort';

  @override
  SettingsState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final defaults = SettingsState.defaults();
    return SettingsState(
      themeMode: _themeModeFrom(prefs.getString(_themeMode)) ?? defaults.themeMode,
      accentColorValue: prefs.getInt(_accentColor) ?? defaults.accentColorValue,
      borderWidth: prefs.getDouble(_borderWidth) ?? defaults.borderWidth,
      shadowOffset: prefs.getDouble(_shadowOffset) ?? defaults.shadowOffset,
      radius: prefs.getDouble(_radius) ?? defaults.radius,
      fontFamily: prefs.getString(_fontFamily) ?? defaults.fontFamily,
      defaultView: _viewFrom(prefs.getString(_defaultView)) ?? defaults.defaultView,
      defaultSort: _sortFrom(prefs.getString(_defaultSort)) ?? defaults.defaultSort,
    );
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  Future<void> setThemeMode(ThemeMode value) async {
    state = state.copyWith(themeMode: value);
    await _prefs.setString(_themeMode, value.name);
  }

  Future<void> setAccentColor(Color value) async {
    state = state.copyWith(accentColorValue: value.toARGB32());
    await _prefs.setInt(_accentColor, value.toARGB32());
  }

  Future<void> setBorderWidth(double value) async {
    state = state.copyWith(borderWidth: value);
    await _prefs.setDouble(_borderWidth, value);
  }

  Future<void> setShadowOffset(double value) async {
    state = state.copyWith(shadowOffset: value);
    await _prefs.setDouble(_shadowOffset, value);
  }

  Future<void> setRadius(double value) async {
    state = state.copyWith(radius: value);
    await _prefs.setDouble(_radius, value);
  }

  Future<void> setFontFamily(String value) async {
    state = state.copyWith(fontFamily: value);
    await _prefs.setString(_fontFamily, value);
  }

  Future<void> setDefaultView(HomeViewMode value) async {
    state = state.copyWith(defaultView: value);
    await _prefs.setString(_defaultView, value.name);
  }

  Future<void> setDefaultSort(SortMode value) async {
    state = state.copyWith(defaultSort: value);
    await _prefs.setString(_defaultSort, value.name);
  }

  Future<void> resetStyle() async {
    final defaults = SettingsState.defaults();
    state = state.copyWith(
      themeMode: defaults.themeMode,
      accentColorValue: defaults.accentColorValue,
      borderWidth: defaults.borderWidth,
      shadowOffset: defaults.shadowOffset,
      radius: defaults.radius,
      fontFamily: defaults.fontFamily,
    );
    await _prefs.remove(_themeMode);
    await _prefs.remove(_accentColor);
    await _prefs.remove(_borderWidth);
    await _prefs.remove(_shadowOffset);
    await _prefs.remove(_radius);
    await _prefs.remove(_fontFamily);
  }

  static ThemeMode? _themeModeFrom(String? value) {
    for (final m in ThemeMode.values) {
      if (m.name == value) return m;
    }
    return null;
  }

  static HomeViewMode? _viewFrom(String? value) {
    for (final v in HomeViewMode.values) {
      if (v.name == value) return v;
    }
    return null;
  }

  static SortMode? _sortFrom(String? value) {
    for (final s in SortMode.values) {
      if (s.name == value) return s;
    }
    return null;
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
