import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/repositories/folders_repository.dart';
import 'package:save_links/data/repositories/links_repository.dart';
import 'package:save_links/data/repositories/tags_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  setupSqliteForTests();

  late AppDatabase db;
  late LinksRepository linksRepo;
  late FoldersRepository foldersRepo;
  late TagsRepository tagsRepo;

  setUp(() {
    db = createTestDatabase();
    linksRepo = LinksRepository(db);
    foldersRepo = FoldersRepository(db);
    tagsRepo = TagsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  LinksCompanion linkCompanion({
    required String url,
    required String normalizedUrl,
    required String network,
    DateTime? createdAt,
    bool isArchived = false,
    bool isFavorite = false,
    int? folderId,
    String metadataStatus = 'pending',
  }) {
    final now = createdAt ?? DateTime.utc(2026, 11, 21, 12, 0, 0);
    return LinksCompanion.insert(
      url: url,
      normalizedUrl: normalizedUrl,
      network: network,
      folderId: Value(folderId),
      isFavorite: Value(isFavorite),
      isArchived: Value(isArchived),
      metadataStatus: Value(metadataStatus),
      createdAt: now,
      updatedAt: now,
    );
  }

  test('creates and watches links, excluding archived by default', () async {
    await linksRepo.create(linkCompanion(
      url: 'https://a.com/1',
      normalizedUrl: 'a.com/1',
      network: 'other',
      createdAt: DateTime.utc(2026, 11, 21, 10),
    ));
    await linksRepo.create(linkCompanion(
      url: 'https://a.com/2',
      normalizedUrl: 'a.com/2',
      network: 'other',
      isArchived: true,
      createdAt: DateTime.utc(2026, 11, 21, 11),
    ));

    final visible = await linksRepo.getAll();
    expect(visible, hasLength(1));
    expect(visible.single.normalizedUrl, 'a.com/1');

    final all = await linksRepo.getAll(includeArchived: true);
    expect(all, hasLength(2));

    final watched = await linksRepo.watchAll().first;
    expect(watched, hasLength(1));
    final watchedAll = await linksRepo.watchAll(includeArchived: true).first;
    expect(watchedAll, hasLength(2));
  });

  test('gets by id, normalizedUrl and watches by id', () async {
    final id = await linksRepo.create(linkCompanion(
      url: 'https://instagram.com/p/1',
      normalizedUrl: 'instagram.com/p/1',
      network: 'instagram',
    ));

    expect((await linksRepo.getById(id))?.network, 'instagram');
    expect(
      (await linksRepo.getByNormalizedUrl('instagram.com/p/1'))?.id,
      id,
    );
    expect((await linksRepo.watchById(id).first)?.id, id);
  });

  test('updates fields, favorite, archived, folder and note', () async {
    final folderId = await foldersRepo.create(
      name: 'F',
      colorValue: 0xFF000000,
      createdAt: DateTime.utc(2026, 11, 21),
    );
    final id = await linksRepo.create(linkCompanion(
      url: 'https://x.com/1',
      normalizedUrl: 'x.com/1',
      network: 'x',
    ));

    await linksRepo.setFavorite(id, isFavorite: true);
    await linksRepo.setArchived(id, isArchived: true);
    await linksRepo.setFolder(id, folderId);
    await linksRepo.setNote(id, 'nota');

    final link = await linksRepo.getById(id);
    expect(link!.isFavorite, isTrue);
    expect(link.isArchived, isTrue);
    expect(link.folderId, folderId);
    expect(link.note, 'nota');

    await linksRepo.updateFields(id, const LinksCompanion(title: Value('Hola')));
    expect((await linksRepo.getById(id))!.title, 'Hola');

    await linksRepo.setFolder(id, null);
    expect((await linksRepo.getById(id))!.folderId, null);
  });

  test('replaces and watches tags for a link, deletes link', () async {
    final tagA = await tagsRepo.create(name: 'a');
    final tagB = await tagsRepo.create(name: 'b');
    final tagC = await tagsRepo.create(name: 'c');
    final linkId = await linksRepo.create(linkCompanion(
      url: 'https://t.me/1',
      normalizedUrl: 't.me/1',
      network: 'telegram',
    ));

    await linksRepo.replaceTagsForLink(linkId, [tagB, tagA, tagB]);
    var tags = await linksRepo.getTagsForLink(linkId);
    expect(tags.map((t) => t.id).toList(), [tagA, tagB]);

    final watched = await linksRepo.watchTagsForLink(linkId).first;
    expect(watched.map((t) => t.name).toList(), ['a', 'b']);

    await linksRepo.replaceTagsForLink(linkId, [tagC]);
    tags = await linksRepo.getTagsForLink(linkId);
    expect(tags.map((t) => t.id).toList(), [tagC]);

    expect(await linksRepo.delete(linkId), 1);
    expect(await linksRepo.getById(linkId), null);
  });
}
