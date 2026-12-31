import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:save_links/data/backup/backup_service.dart';
import 'package:save_links/data/database/app_database.dart';

import '../../helpers/test_database.dart';

void main() {
  setupSqliteForTests();

  test('export/import round trip restores data and skips duplicates', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final service = BackupService(db);

    final folderId = await db.into(db.folders).insert(
          FoldersCompanion.insert(
            name: 'Trabajo',
            colorValue: 0xFFFFD93D,
            emoji: const Value('folder'),
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        );
    final tagId = await db.into(db.tags).insert(TagsCompanion.insert(name: 'flutter'));
    final linkId = await db.into(db.links).insert(
          LinksCompanion.insert(
            url: 'https://example.com/a',
            normalizedUrl: 'example.com/a',
            title: const Value('A'),
            network: 'other',
            folderId: Value(folderId),
            createdAt: DateTime.utc(2026, 1, 1),
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
        );
    await db.into(db.linkTags).insert(LinkTagsCompanion.insert(linkId: linkId, tagId: tagId));

    final exported = await service.exportJson();
    final jsonString = jsonEncode(exported);

    final db2 = createTestDatabase();
    addTearDown(db2.close);
    final service2 = BackupService(db2);
    final result = await service2.importFromJsonString(jsonString);
    expect(result.added, 1);
    expect(result.skipped, 0);
    expect((await db2.select(db2.links).get()).length, 1);
    expect((await db2.select(db2.folders).get()).length, 1);
    expect((await db2.select(db2.tags).get()).length, 1);

    final result2 = await service2.importFromJsonString(jsonString);
    expect(result2.added, 0);
    expect(result2.skipped, 1);
    expect((await db2.select(db2.links).get()).length, 1);
  });

  test('rechaza un archivo con formato invalido', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final service = BackupService(db);

    expect(() => service.importFromJsonString('[]'), throwsFormatException);
    expect(() => service.importFromJsonString('{'), throwsFormatException);
  });

  test('rechaza una version de backup no soportada', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final service = BackupService(db);

    expect(
      () => service.importFromJsonString(jsonEncode({'version': 99})),
      throwsFormatException,
    );
  });

  test('acepta backups de version 2', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final service = BackupService(db);

    final result = await service.importFromJsonString(
      jsonEncode({
        'version': 2,
        'links': [
          {'url': 'https://example.com/v2', 'network': 'other'},
        ],
      }),
    );

    expect(result.added, 1);
  });

  test('los links importados con metadatos quedan en done y el resto en pending', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final service = BackupService(db);

    await service.importFromJsonString(
      jsonEncode({
        'version': 1,
        'links': [
          {'url': 'https://example.com/con-titulo', 'title': 'Con titulo', 'network': 'other'},
          {'url': 'https://example.com/sin-titulo', 'network': 'other'},
        ],
      }),
    );

    final links = await db.select(db.links).get();
    final withTitle = links.firstWhere((l) => l.url.endsWith('con-titulo'));
    final withoutTitle = links.firstWhere((l) => l.url.endsWith('sin-titulo'));
    expect(withTitle.metadataStatus, 'done');
    expect(withoutTitle.metadataStatus, 'pending');
  });

  test('detecta duplicados dentro del mismo archivo usando la URL normalizada', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final service = BackupService(db);

    final result = await service.importFromJsonString(
      jsonEncode({
        'version': 1,
        'links': [
          {'url': 'https://example.com/a', 'network': 'other'},
          {'url': 'https://www.example.com/a?utm_source=x', 'network': 'other'},
        ],
      }),
    );

    expect(result.added, 1);
    expect(result.skipped, 1);
    expect((await db.select(db.links).get()).length, 1);
  });
}
