import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/metadata/metadata_provider.dart';
import 'package:save_links/data/metadata/metadata_service.dart';
import 'package:save_links/data/repositories/links_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setupSqliteForTests();

  Future<int> insertLink(AppDatabase db) {
    return db.into(db.links).insert(
          LinksCompanion.insert(
            url: 'https://example.com/a',
            normalizedUrl: 'example.com/a',
            network: 'other',
            createdAt: DateTime.utc(2026, 1, 1),
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
        );
  }

  test('guarda los metadatos y marca el link como done', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final repo = LinksRepository(db);
    final service = MetadataService(
      client: MockClient(
        (_) async => http.Response(
          '<html><head><meta property="og:title" content="Hola"></head></html>',
          200,
        ),
      ),
    );
    addTearDown(service.dispose);
    final id = await insertLink(db);

    await fetchAndStoreMetadata(
      service: service,
      repo: repo,
      linkId: id,
      url: 'https://example.com/a',
    );

    final link = await repo.getById(id);
    expect(link!.title, 'Hola');
    expect(link.metadataStatus, 'done');
  });

  test('marca el link como failed cuando el servidor responde con error', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final repo = LinksRepository(db);
    final service = MetadataService(
      client: MockClient((_) async => http.Response('error', 500)),
    );
    addTearDown(service.dispose);
    final id = await insertLink(db);

    await fetchAndStoreMetadata(
      service: service,
      repo: repo,
      linkId: id,
      url: 'https://example.com/a',
    );

    final link = await repo.getById(id);
    expect(link!.title, isNull);
    expect(link.metadataStatus, 'failed');
  });

  test('marca el link como failed cuando no hay conexion', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final repo = LinksRepository(db);
    final service = MetadataService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    addTearDown(service.dispose);
    final id = await insertLink(db);

    await fetchAndStoreMetadata(
      service: service,
      repo: repo,
      linkId: id,
      url: 'https://example.com/a',
    );

    final link = await repo.getById(id);
    expect(link!.metadataStatus, 'failed');
  });
}
