import 'dart:ffi';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  open.overrideFor(OperatingSystem.linux, _openSqliteOnLinux);
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('PRAGMA foreign_keys = ON');
        },
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('inserts and queries folders, tags and links', () async {
    final now = DateTime.utc(2026, 11, 21);

    final folderId = await db.into(db.folders).insert(
          FoldersCompanion.insert(
            name: 'Colección',
            colorValue: 0xFFFFD93D,
            emoji: const Value('📁'),
            sortOrder: const Value(1),
            createdAt: now,
          ),
        );

    final tagId = await db.into(db.tags).insert(
          TagsCompanion.insert(
            name: 'flutter',
            colorValue: const Value(0xFFA3E635),
          ),
        );

    final linkId = await db.into(db.links).insert(
          LinksCompanion.insert(
            url: 'https://www.instagram.com/p/abc123/',
            normalizedUrl: 'instagram.com/p/abc123',
            title: const Value('Un post'),
            description: const Value('Descripción'),
            author: const Value('autor'),
            thumbnailUrl: const Value('https://img.test/thumb.jpg'),
            note: const Value('nota'),
            network: 'instagram',
            folderId: Value(folderId),
            isFavorite: const Value(true),
            isArchived: const Value(false),
            metadataStatus: const Value('done'),
            createdAt: now,
            updatedAt: now,
          ),
        );

    await db.into(db.linkTags).insert(
          LinkTagsCompanion.insert(linkId: linkId, tagId: tagId),
        );

    final folders = await db.select(db.folders).get();
    expect(folders, hasLength(1));
    expect(folders.single.id, folderId);
    expect(folders.single.name, 'Colección');
    expect(folders.single.emoji, '📁');

    final tags = await db.select(db.tags).get();
    expect(tags, hasLength(1));
    expect(tags.single.id, tagId);
    expect(tags.single.name, 'flutter');

    final links = await db.select(db.links).get();
    expect(links, hasLength(1));
    final link = links.single;
    expect(link.id, linkId);
    expect(link.normalizedUrl, 'instagram.com/p/abc123');
    expect(link.network, 'instagram');
    expect(link.folderId, folderId);
    expect(link.isFavorite, isTrue);
    expect(link.metadataStatus, 'done');

    final linkTags = await db.select(db.linkTags).get();
    expect(linkTags, hasLength(1));
    expect(linkTags.single.linkId, linkId);
    expect(linkTags.single.tagId, tagId);
  });

  test('deleting a folder sets folderId to null on links', () async {
    final now = DateTime.utc(2026, 11, 21);
    final folderId = await db.into(db.folders).insert(
          FoldersCompanion.insert(
            name: 'Temporal',
            colorValue: 0xFF4D96FF,
            createdAt: now,
          ),
        );
    final linkId = await db.into(db.links).insert(
          LinksCompanion.insert(
            url: 'https://x.com/a/status/1',
            normalizedUrl: 'x.com/a/status/1',
            network: 'x',
            folderId: Value(folderId),
            createdAt: now,
            updatedAt: now,
          ),
        );

    await (db.delete(db.folders)..where((t) => t.id.equals(folderId))).go();

    final link = await (db.select(db.links)
          ..where((t) => t.id.equals(linkId)))
        .getSingle();
    expect(link.folderId, null);
  });

  test('deleting a link cascades to link_tags', () async {
    final now = DateTime.utc(2026, 11, 21);
    final tagId = await db.into(db.tags).insert(
          TagsCompanion.insert(name: 'tag'),
        );
    final linkId = await db.into(db.links).insert(
          LinksCompanion.insert(
            url: 'https://tiktok.com/@u/video/1',
            normalizedUrl: 'tiktok.com/@u/video/1',
            network: 'tiktok',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db.into(db.linkTags).insert(
          LinkTagsCompanion.insert(linkId: linkId, tagId: tagId),
        );

    await (db.delete(db.links)..where((t) => t.id.equals(linkId))).go();

    final linkTags = await db.select(db.linkTags).get();
    expect(linkTags, isEmpty);
  });
}
