import 'package:flutter/material.dart';

import 'package:save_links/core/widgets/brutal_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrutalAppBar(title: 'Ajustes'),
      body: Center(
        child: Text(
          'Ajustes',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
