import 'package:flutter_test/flutter_test.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/repositories/tags_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setupSqliteForTests();

  late AppDatabase db;
  late TagsRepository repo;

  setUp(() {
    db = createTestDatabase();
    repo = TagsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('creates tags in lowercase and lists/watches them', () async {
    await repo.create(name: 'Flutter', colorValue: 0xFF4D96FF);
    await repo.create(name: 'dart');

    final all = await repo.getAll();
    expect(all.map((t) => t.name), ['dart', 'flutter']);

    final watched = await repo.watchAll().first;
    expect(watched, hasLength(2));
  });

  test('gets by id and name, getOrCreate is idempotent', () async {
    final id = await repo.create(name: 'Video');
    final byId = await repo.getById(id);
    expect(byId, isNotNull);
    expect(byId!.name, 'video');

    final byName = await repo.getByName('VIDEO');
    expect(byName?.id, id);

    final existing = await repo.getOrCreate(name: 'video');
    expect(existing.id, id);
    expect(await repo.getAll(), hasLength(1));

    final created = await repo.getOrCreate(name: 'nuevo');
    expect(created.name, 'nuevo');
    expect(await repo.getAll(), hasLength(2));
  });

  test('updates normalized name and deletes tag', () async {
    final id = await repo.create(name: 'old');
    final tag = (await repo.getById(id))!;
    await repo.update(tag.copyWith(name: '  NewName  '));

    expect((await repo.getById(id))!.name, 'newname');
    expect(await repo.delete(id), 1);
    expect(await repo.getById(id), isNull);
  });
}
