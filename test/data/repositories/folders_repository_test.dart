import 'package:flutter_test/flutter_test.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/repositories/folders_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setupSqliteForTests();

  late AppDatabase db;
  late FoldersRepository repo;

  setUp(() {
    db = createTestDatabase();
    repo = FoldersRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('creates, lists and watches folders', () async {
    final id = await repo.create(
      name: 'Videos',
      colorValue: 0xFFFFD93D,
      emoji: '🎬',
      sortOrder: 2,
      createdAt: DateTime.utc(2026, 11, 21),
    );
    await repo.create(
      name: 'Lecturas',
      colorValue: 0xFF4D96FF,
      sortOrder: 1,
      createdAt: DateTime.utc(2026, 11, 21),
    );

    final all = await repo.getAll();
    expect(all, hasLength(2));
    // Ordered by sortOrder asc, then name.
    expect(all.first.name, 'Lecturas');
    expect(all.last.id, id);
    expect(all.last.emoji, '🎬');

    final watched = await repo.watchAll().first;
    expect(watched.map((f) => f.name), ['Lecturas', 'Videos']);
  });

  test('gets by id, updates and deletes folder', () async {
    final id = await repo.create(
      name: 'Temp',
      colorValue: 0xFFA3E635,
      createdAt: DateTime.utc(2026, 11, 21),
    );

    final folder = await repo.getById(id);
    expect(folder, isNotNull);
    expect(folder!.name, 'Temp');

    final updated = folder.copyWith(name: 'Actualizada', sortOrder: 5);
    expect(await repo.update(updated), isTrue);
    expect((await repo.getById(id))!.name, 'Actualizada');

    expect(await repo.delete(id), 1);
    expect(await repo.getById(id), isNull);
  });
}
