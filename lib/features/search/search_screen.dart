import 'package:flutter/material.dart';

import 'package:save_links/core/widgets/brutal_app_bar.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const BrutalAppBar(title: 'Buscar'),
      body: Center(
        child: Text(
          'Buscar',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
