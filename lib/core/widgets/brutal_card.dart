import 'package:cached_network_image/cached_network_image.dart';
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
    this.thumbnailUrl,
    this.onTap,
  });

  final String title;
  final String url;
  final String networkLabel;
  final Color networkColor;
  final String? folderLabel;
  final String? dateLabel;
  final String? thumbnailUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);
    final thumb = thumbnailUrl;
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

    final Widget content;
    if (thumb != null && thumb.isNotEmpty) {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: body),
          const SizedBox(width: 10),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: networkColor,
              border: brutal.border,
              borderRadius: brutal.borderRadius,
            ),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              imageUrl: thumb,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (_, _) => const SizedBox.shrink(),
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ],
      );
    } else {
      content = body;
    }

    final card = BrutalBox(
      padding: const EdgeInsets.all(12),
      child: content,
    );

    if (onTap == null) return card;
    return _PressableCard(onTap: onTap!, child: card);
  }
}

/// Compact card for the grid view: preview image on top, title and date below.
class BrutalGridCard extends StatelessWidget {
  const BrutalGridCard({
    super.key,
    required this.title,
    required this.networkLabel,
    required this.networkColor,
    required this.networkIcon,
    this.thumbnailUrl,
    this.dateLabel,
    this.onTap,
  });

  final String title;
  final String networkLabel;
  final Color networkColor;
  final String networkIcon;
  final String? thumbnailUrl;
  final String? dateLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);
    final thumb = thumbnailUrl;

    final fallback = Container(
      color: networkColor,
      alignment: Alignment.center,
      child: Text(
        networkIcon,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: brutal.ink,
        ),
      ),
    );

    final Widget image;
    if (thumb != null && thumb.isNotEmpty) {
      image = CachedNetworkImage(
        imageUrl: thumb,
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      );
    } else {
      image = fallback;
    }

    final card = BrutalBox(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: brutal.border,
                borderRadius: brutal.borderRadius,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  image,
                  Positioned(
                    left: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: networkColor,
                        border: brutal.border,
                        borderRadius: brutal.borderRadius,
                      ),
                      child: Text(
                        networkLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: brutal.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (dateLabel != null) ...[
            const SizedBox(height: 4),
            Text(dateLabel!, style: theme.textTheme.labelSmall),
          ],
        ],
      ),
    );

    if (onTap == null) return card;
    return _PressableCard(onTap: onTap!, child: card);
  }
}


class _PressableCard extends StatefulWidget {
  const _PressableCard({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
