import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/database/database_provider.dart';

class TagsRepository {
  TagsRepository(this._db);

  final AppDatabase _db;

  Stream<List<Tag>> watchAll() {
    return (_db.select(_db.tags)..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<Tag>> getAll() {
    return (_db.select(_db.tags)..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<Tag?> getById(int id) {
    return (_db.select(_db.tags)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<Tag?> getByName(String name) {
    final normalized = name.trim().toLowerCase();
    return (_db.select(_db.tags)..where((t) => t.name.equals(normalized)))
        .getSingleOrNull();
  }

  Future<int> create({required String name, int? colorValue}) {
    final normalized = name.trim().toLowerCase();
    return _db.into(_db.tags).insert(
          TagsCompanion.insert(
            name: normalized,
            colorValue: Value(colorValue),
          ),
        );
  }

  Future<Tag> getOrCreate({required String name, int? colorValue}) async {
    final normalized = name.trim().toLowerCase();
    final existing = await getByName(normalized);
    if (existing != null) return existing;
    final id = await create(name: normalized, colorValue: colorValue);
    return (await getById(id))!;
  }

  Future<bool> update(Tag tag) {
    final normalized = tag.copyWith(name: tag.name.trim().toLowerCase());
    return _db.update(_db.tags).replace(normalized);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.tags)..where((t) => t.id.equals(id))).go();
  }
}

final tagsRepositoryProvider = Provider<TagsRepository>((ref) {
  return TagsRepository(ref.watch(appDatabaseProvider));
});

final tagsStreamProvider = StreamProvider<List<Tag>>((ref) {
  return ref.watch(tagsRepositoryProvider).watchAll();
});
