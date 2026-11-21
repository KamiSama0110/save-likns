import 'package:flutter/material.dart';

import 'package:save_links/core/widgets/brutal_app_bar.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrutalAppBar(title: 'Colecciones'),
      body: Center(
        child: Text(
          'Colecciones',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
