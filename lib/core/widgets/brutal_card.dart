import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/widgets/brutal_box.dart';

class BrutalCard extends StatelessWidget {
  const BrutalCard({
    super.key,
    required this.title,
    required this.url,
    required this.networkLabel,
    required this.networkColor,
    this.folderLabel,
    this.dateLabel,
    this.onTap,
  });

  final String title;
  final String url;
  final String networkLabel;
  final Color networkColor;
  final String? folderLabel;
  final String? dateLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: networkColor,
                border: brutal.border,
                borderRadius: brutal.borderRadius,
              ),
              child: Text(
                networkLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: brutal.ink,
                ),
              ),
            ),
            if (folderLabel != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  folderLabel!,
                  style: theme.textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ] else
              const Spacer(),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          url,
          style: theme.textTheme.labelMedium?.copyWith(
            color: brutal.ink.withValues(alpha: 0.8),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (dateLabel != null) ...[
          const SizedBox(height: 6),
          Text(dateLabel!, style: theme.textTheme.labelSmall),
        ],
      ],
    );

    final card = BrutalBox(
      padding: const EdgeInsets.all(12),
      child: body,
    );

    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}
