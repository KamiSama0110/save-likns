import 'package:flutter/material.dart';

import 'package:save_links/core/router.dart';
import 'package:save_links/core/theme/app_theme.dart';
import 'package:save_links/core/theme/brutal_theme.dart';

class SaveLinksApp extends StatelessWidget {
  const SaveLinksApp({super.key});

  @override
  Widget build(BuildContext context) {
    final light = BrutalTheme.light();
    final dark = BrutalTheme.dark();
    return MaterialApp.router(
      title: 'Save Links',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(light),
      darkTheme: AppTheme.dark(dark),
      routerConfig: appRouter,
    );
  }
}
