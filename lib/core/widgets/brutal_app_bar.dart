import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_theme.dart';

class BrutalAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrutalAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
  });

  final String title;
  final List<Widget>? actions;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Container(
        height: preferredSize.height,
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: brutal.boxDecoration(color: brutal.surface),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ...?actions,
          ],
        ),
      ),
    );
  }
}
