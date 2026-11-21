import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/database/database_provider.dart';

class FoldersRepository {
  FoldersRepository(this._db);

  final AppDatabase _db;

  Stream<List<Folder>> watchAll() {
    return (_db.select(_db.folders)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .watch();
  }

  Future<List<Folder>> getAll() {
    return (_db.select(_db.folders)
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  Future<Folder?> getById(int id) {
    return (_db.select(_db.folders)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> create({
    required String name,
    required int colorValue,
    String? emoji,
    int sortOrder = 0,
    DateTime? createdAt,
  }) {
    return _db.into(_db.folders).insert(
          FoldersCompanion.insert(
            name: name,
            colorValue: colorValue,
            emoji: Value(emoji),
            sortOrder: Value(sortOrder),
            createdAt: createdAt ?? DateTime.now(),
          ),
        );
  }

  Future<bool> update(Folder folder) {
    return _db.update(_db.folders).replace(folder);
  }

  Future<int> delete(int id) {
    return (_db.delete(_db.folders)..where((t) => t.id.equals(id))).go();
  }
}

final foldersRepositoryProvider = Provider<FoldersRepository>((ref) {
  return FoldersRepository(ref.watch(appDatabaseProvider));
});

final foldersStreamProvider = StreamProvider<List<Folder>>((ref) {
  return ref.watch(foldersRepositoryProvider).watchAll();
});
