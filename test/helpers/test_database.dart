import 'dart:ffi';

import 'package:drift/native.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:sqlite3/open.dart';

DynamicLibrary _openSqliteOnLinux() {
  for (final name in const [
    'libsqlite3.so',
    'libsqlite3.so.0',
    '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0',
  ]) {
    try {
      return DynamicLibrary.open(name);
    } catch (_) {
      // Try next candidate.
    }
  }
  throw StateError('Could not load libsqlite3 for tests.');
}

void setupSqliteForTests() {
  open.overrideFor(OperatingSystem.linux, _openSqliteOnLinux);
}

AppDatabase createTestDatabase() {
  return AppDatabase(
    NativeDatabase.memory(
      setup: (rawDb) {
        rawDb.execute('PRAGMA foreign_keys = ON');
      },
    ),
  );
}
