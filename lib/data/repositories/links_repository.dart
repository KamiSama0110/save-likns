import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/database/database_provider.dart';

class LinksRepository {
  LinksRepository(this._db);

  final AppDatabase _db;

  Stream<List<Link>> watchAll({bool includeArchived = false}) {
    final query = _db.select(_db.links);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch();
  }

  Future<List<Link>> getAll({bool includeArchived = false}) {
    final query = _db.select(_db.links);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.get();
  }

  Future<Link?> getById(int id) {
    return (_db.select(_db.links)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<Link?> watchById(int id) {
    return (_db.select(_db.links)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<Link?> getByNormalizedUrl(String normalizedUrl) {
    return (_db.select(_db.links)
          ..where((t) => t.normalizedUrl.equals(normalizedUrl)))
        .getSingleOrNull();
  }

  Future<int> create(LinksCompanion entry) {
    return _db.into(_db.links).insert(entry);
  }

  Future<bool> update(Link link) {
    return _db.update(_db.links).replace(link);
  }

  Future<int> updateFields(int id, LinksCompanion companion) {
    return (_db.update(_db.links)..where((t) => t.id.equals(id))).write(
      companion.copyWith(updatedAt: Value(DateTime.now())),
    );
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.links)..where((t) => t.id.equals(id))).go();
  }

  Future<int> restore(Link link, {List<int> tagIds = const []}) async {
    return _db.transaction(() async {
      final id = await _db.into(_db.links).insert(
            LinksCompanion.insert(
              url: link.url,
              normalizedUrl: link.normalizedUrl,
              title: Value(link.title),
              description: Value(link.description),
              author: Value(link.author),
              thumbnailUrl: Value(link.thumbnailUrl),
              network: link.network,
              folderId: Value(link.folderId),
              note: Value(link.note),
              isFavorite: Value(link.isFavorite),
              isArchived: Value(link.isArchived),
              metadataStatus: Value(link.metadataStatus),
              createdAt: link.createdAt,
              updatedAt: DateTime.now(),
            ),
          );
      for (final tagId in tagIds.toSet()) {
        await _db.into(_db.linkTags).insert(
              LinkTagsCompanion.insert(linkId: id, tagId: tagId),
            );
      }
      return id;
    });
  }

  Future<int> setFavorite(int id, {required bool isFavorite}) {
    return updateFields(id, LinksCompanion(isFavorite: Value(isFavorite)));
  }

  Future<int> setArchived(int id, {required bool isArchived}) {
    return updateFields(id, LinksCompanion(isArchived: Value(isArchived)));
  }

  Future<int> setFolder(int id, int? folderId) {
    return updateFields(id, LinksCompanion(folderId: Value(folderId)));
  }

  Future<int> setNote(int id, String? note) {
    return updateFields(id, LinksCompanion(note: Value(note)));
  }

  Stream<List<Tag>> watchTagsForLink(int linkId) {
    final query = _db.select(_db.tags).join([
      innerJoin(_db.linkTags, _db.linkTags.tagId.equalsExp(_db.tags.id)),
    ])
      ..where(_db.linkTags.linkId.equals(linkId))
      ..orderBy([OrderingTerm.asc(_db.tags.name)]);
    return query.watch().map(
          (rows) => rows.map((row) => row.readTable(_db.tags)).toList(),
        );
  }

  Future<List<Tag>> getTagsForLink(int linkId) {
    final query = _db.select(_db.tags).join([
      innerJoin(_db.linkTags, _db.linkTags.tagId.equalsExp(_db.tags.id)),
    ])
      ..where(_db.linkTags.linkId.equals(linkId))
      ..orderBy([OrderingTerm.asc(_db.tags.name)]);
    return query.get().then(
          (rows) => rows.map((row) => row.readTable(_db.tags)).toList(),
        );
  }

  Future<void> replaceTagsForLink(int linkId, List<int> tagIds) async {
    await _db.transaction(() async {
      await (_db.delete(_db.linkTags)
            ..where((t) => t.linkId.equals(linkId)))
          .go();
      for (final tagId in tagIds.toSet()) {
        await _db.into(_db.linkTags).insert(
              LinkTagsCompanion.insert(linkId: linkId, tagId: tagId),
            );
      }
    });
  }
}

final linksRepositoryProvider = Provider<LinksRepository>((ref) {
  return LinksRepository(ref.watch(appDatabaseProvider));
});

final linksStreamProvider = StreamProvider<List<Link>>((ref) {
  return ref.watch(linksRepositoryProvider).watchAll(includeArchived: true);
});
