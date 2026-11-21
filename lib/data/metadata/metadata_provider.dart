import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/metadata/metadata_service.dart';
import 'package:save_links/data/repositories/links_repository.dart';

final metadataServiceProvider = Provider<MetadataService>((ref) {
  final service = MetadataService();
  ref.onDispose(service.dispose);
  return service;
});

Future<void> fetchAndStoreMetadata(WidgetRef ref, int linkId, String url) async {
  final service = ref.read(metadataServiceProvider);
  final repo = ref.read(linksRepositoryProvider);
  try {
    final metadata = await service.fetch(url);
    if (metadata == null) {
      await repo.updateFields(
        linkId,
        const LinksCompanion(metadataStatus: Value('failed')),
      );
      return;
    }
    await repo.updateFields(
      linkId,
      LinksCompanion(
        title: metadata.title != null ? Value(metadata.title) : const Value.absent(),
        description: metadata.description != null
            ? Value(metadata.description)
            : const Value.absent(),
        author: metadata.author != null ? Value(metadata.author) : const Value.absent(),
        thumbnailUrl: metadata.thumbnailUrl != null
            ? Value(metadata.thumbnailUrl)
            : const Value.absent(),
        metadataStatus: const Value('done'),
      ),
    );
  } catch (_) {
    await repo.updateFields(
      linkId,
      const LinksCompanion(metadataStatus: Value('failed')),
    );
  }
}
