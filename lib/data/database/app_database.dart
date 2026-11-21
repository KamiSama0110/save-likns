import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:save_links/data/database/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Folders, Tags, Links, LinkTags])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'save_links'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
