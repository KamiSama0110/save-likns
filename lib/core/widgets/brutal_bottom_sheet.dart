import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_theme.dart';

class BrutalBottomSheet extends StatelessWidget {
  const BrutalBottomSheet({
    super.key,
    required this.child,
    this.title,
  });

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final brutal = Theme.of(context).extension<BrutalTheme>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? BrutalTheme.dark()
            : BrutalTheme.light());
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: brutal.boxDecoration(color: brutal.surface),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title!, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
