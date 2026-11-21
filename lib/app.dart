import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/core/router.dart';
import 'package:save_links/core/theme/app_theme.dart';
import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/features/settings/settings_provider.dart';

class SaveLinksApp extends ConsumerWidget {
  const SaveLinksApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final accent = Color(settings.accentColorValue);
    final light = BrutalTheme.light(
      accent: accent,
      borderWidth: settings.borderWidth,
      shadowOffset: settings.shadowOffset,
      radius: settings.radius,
      fontFamily: settings.fontFamily,
    );
    final dark = BrutalTheme.dark(
      accent: accent,
      borderWidth: settings.borderWidth,
      shadowOffset: settings.shadowOffset,
      radius: settings.radius,
      fontFamily: settings.fontFamily,
    );
    return MaterialApp.router(
      title: 'Save Links',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(light),
      darkTheme: AppTheme.dark(dark),
      themeMode: settings.themeMode,
      routerConfig: appRouter,
    );
  }
}
