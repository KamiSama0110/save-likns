import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/core/widgets/brutal_app_bar.dart';
import 'package:save_links/core/widgets/brutal_box.dart';
import 'package:save_links/core/widgets/dismissible_link_tile.dart';
import 'package:save_links/data/repositories/folders_repository.dart';
import 'package:save_links/data/repositories/links_repository.dart';

class FolderLinksScreen extends ConsumerWidget {
  const FolderLinksScreen({super.key, required this.folderId});
  final int folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersStreamProvider);
    final linksAsync = ref.watch(linksStreamProvider);
    final folder = foldersAsync.valueOrNull?.where((f) => f.id == folderId).firstOrNull;

    return Scaffold(
      appBar: BrutalAppBar(
        title: folder?.name ?? 'Colección',
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
      ),
      body: linksAsync.when(
        data: (allLinks) {
          final links = allLinks.where((l) => l.folderId == folderId && !l.isArchived).toList();
          if (links.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: BrutalBox(
                  padding: const EdgeInsets.all(20),
                  child: Text('Esta colección no tiene links todavía.', style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            itemCount: links.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => DismissibleLinkTile(link: links[index]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No se pudieron cargar los links de la colección.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge))),
      ),
    );
  }
}
