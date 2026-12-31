import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/utils/network_detector.dart';
import 'package:save_links/core/widgets/brutal_card.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/repositories/links_repository.dart';

class DismissibleLinkTile extends ConsumerWidget {
  const DismissibleLinkTile({super.key, required this.link, this.compact = false});

  final Link link;

  /// Grid layout: preview image on top instead of the side thumbnail.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brutal = BrutalTheme.of(context);
    final net = SocialNetwork.values.byName(link.network);
    final date = DateFormat('d MMM y', 'es').format(link.createdAt);
    void openDetail() => context.push('/home/link/${link.id}');
    final Widget card = compact
        ? BrutalGridCard(
            title: link.title ?? link.url,
            networkLabel: net.label.toLowerCase(),
            networkColor: net.color,
            networkIcon: net.icon,
            thumbnailUrl: link.thumbnailUrl,
            dateLabel: date,
            onTap: openDetail,
          )
        : BrutalCard(
            title: link.title ?? link.url,
            url: link.url,
            networkLabel: net.label.toLowerCase(),
            networkColor: net.color,
            thumbnailUrl: link.thumbnailUrl,
            dateLabel: date,
            onTap: openDetail,
          );

    return Dismissible(
      key: ValueKey('link-${link.id}-${link.isArchived}-${link.updatedAt.millisecondsSinceEpoch}'),
      direction: DismissDirection.horizontal,
      background: _SwipeBg(
        alignment: Alignment.centerLeft,
        color: brutal.accent,
        icon: link.isArchived ? Icons.unarchive : Icons.archive,
        label: link.isArchived ? 'Desarchivar' : 'Archivar',
      ),
      secondaryBackground: const _SwipeBg(
        alignment: Alignment.centerRight,
        color: Color(0xFFFF5C5C),
        icon: Icons.delete,
        label: 'Eliminar',
      ),
      confirmDismiss: (direction) async {
        final repo = ref.read(linksRepositoryProvider);
        final messenger = ScaffoldMessenger.of(context);
        try {
          if (direction == DismissDirection.startToEnd) {
            final next = !link.isArchived;
            await repo.setArchived(link.id, isArchived: next);
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(SnackBar(
              content: Text(next ? 'Link archivado' : 'Link desarchivado'),
              action: SnackBarAction(
                label: 'Deshacer',
                onPressed: () => repo.setArchived(link.id, isArchived: !next),
              ),
            ));
            return false;
          }
          final tags = await repo.getTagsForLink(link.id);
          final tagIds = tags.map((t) => t.id).toList();
          await repo.delete(link.id);
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(SnackBar(
            content: const Text('Link eliminado'),
            action: SnackBarAction(
              label: 'Deshacer',
              onPressed: () => repo.restore(link, tagIds: tagIds),
            ),
          ));
        } catch (_) {
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(const SnackBar(content: Text('No se pudo completar la acción')));
        }
        return false;
      },
      child: card,
    );
  }
}

class _SwipeBg extends StatelessWidget {
  const _SwipeBg({required this.alignment, required this.color, required this.icon, required this.label});
  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final right = alignment == Alignment.centerRight;
    return Container(
      decoration: brutal.boxDecoration(color: color, shadowOffsetOverride: 0),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!right) ...[Icon(icon, color: brutal.ink), const SizedBox(width: 8)],
          Text(label, style: TextStyle(color: brutal.ink, fontWeight: FontWeight.w700)),
          if (right) ...[const SizedBox(width: 8), Icon(icon, color: brutal.ink)],
        ],
      ),
    );
  }
}
