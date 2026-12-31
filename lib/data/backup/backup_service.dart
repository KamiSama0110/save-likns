import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:save_links/core/utils/url_utils.dart';
import 'package:save_links/data/database/app_database.dart';

class BackupImportResult {
  const BackupImportResult({required this.added, required this.skipped});

  final int added;
  final int skipped;
}

class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  /// Versions of the backup format this service can import.
  static const Set<int> _supportedVersions = {1, 2};

  Future<String> exportJsonString() async {
    final payload = await exportJson();
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  String defaultBackupFileName() {
    final timestamp = DateFormat('yyyyMMdd').format(DateTime.now());
    return 'save_links_backup_$timestamp.json';
  }

  Future<Map<String, dynamic>> exportJson() async {
    final folders = await (_db.select(_db.folders)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.name)]))
        .get();
    final tags = await (_db.select(_db.tags)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
    final links = await (_db.select(_db.links)..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    final linkTags = await _db.select(_db.linkTags).get();

    final folderById = {for (final f in folders) f.id: f.name};
    final tagById = {for (final t in tags) t.id: t.name};
    final tagsByLink = <int, List<String>>{};
    for (final lt in linkTags) {
      final tagName = tagById[lt.tagId];
      if (tagName == null) continue;
      tagsByLink.putIfAbsent(lt.linkId, () => []).add(tagName);
    }

    return {
      'version': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'folders': [
        for (final f in folders)
          {
            'name': f.name,
            'colorValue': f.colorValue,
            'emoji': f.emoji,
            'sortOrder': f.sortOrder,
          },
      ],
      'tags': [
        for (final t in tags)
          {
            'name': t.name,
            'colorValue': t.colorValue,
          },
      ],
      'links': [
        for (final l in links)
          {
            'url': l.url,
            'title': l.title,
            'description': l.description,
            'author': l.author,
            'thumbnailUrl': l.thumbnailUrl,
            'network': l.network,
            'folder': l.folderId == null ? null : folderById[l.folderId],
            'tags': (tagsByLink[l.id] ?? <String>[])..sort(),
            'note': l.note,
            'isFavorite': l.isFavorite,
            'isArchived': l.isArchived,
            'createdAt': l.createdAt.toUtc().toIso8601String(),
          },
      ],
    };
  }

  Future<BackupImportResult> importFromJsonString(String jsonString) async {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Formato de backup inválido');
    }
    final version = decoded['version'];
    if (!_supportedVersions.contains(version)) {
      throw FormatException('Versión de backup no soportada: $version');
    }

    final foldersRaw = (decoded['folders'] as List?) ?? const [];
    final tagsRaw = (decoded['tags'] as List?) ?? const [];
    final linksRaw = (decoded['links'] as List?) ?? const [];

    var added = 0;
    var skipped = 0;

    await _db.transaction(() async {
      final folderIdByName = <String, int>{};
      for (final f in await _db.select(_db.folders).get()) {
        folderIdByName[f.name] = f.id;
      }
      for (final raw in foldersRaw.whereType<Map>()) {
        final name = (raw['name'] as String?)?.trim();
        if (name == null || name.isEmpty) continue;
        if (folderIdByName.containsKey(name)) continue;
        final id = await _db.into(_db.folders).insert(
              FoldersCompanion.insert(
                name: name,
                colorValue: (raw['colorValue'] as num?)?.toInt() ?? 0xFFFFD93D,
                emoji: Value(raw['emoji'] as String?),
                sortOrder: Value((raw['sortOrder'] as num?)?.toInt() ?? 0),
                createdAt: DateTime.now(),
              ),
            );
        folderIdByName[name] = id;
      }

      final tagIdByName = <String, int>{};
      for (final t in await _db.select(_db.tags).get()) {
        tagIdByName[t.name] = t.id;
      }
      for (final raw in tagsRaw.whereType<Map>()) {
        final name = (raw['name'] as String?)?.trim().toLowerCase();
        if (name == null || name.isEmpty) continue;
        if (tagIdByName.containsKey(name)) continue;
        final id = await _db.into(_db.tags).insert(
              TagsCompanion.insert(
                name: name,
                colorValue: Value((raw['colorValue'] as num?)?.toInt()),
              ),
            );
        tagIdByName[name] = id;
      }

      final existingUrls = {
        for (final l in await _db.select(_db.links).get()) l.normalizedUrl,
      };

      for (final raw in linksRaw.whereType<Map>()) {
        final url = (raw['url'] as String?)?.trim();
        if (url == null || url.isEmpty) continue;
        final normalized = normalizeUrl(url);
        if (existingUrls.contains(normalized)) {
          skipped++;
          continue;
        }

        final folderName = (raw['folder'] as String?)?.trim();
        final folderId = folderName == null ? null : folderIdByName[folderName];
        final createdAt =
            DateTime.tryParse(raw['createdAt'] as String? ?? '')?.toUtc() ?? DateTime.now().toUtc();
        final title = raw['title'] as String?;
        final thumbnailUrl = raw['thumbnailUrl'] as String?;
        final hasMetadata = (title?.trim().isNotEmpty ?? false) ||
            (thumbnailUrl?.trim().isNotEmpty ?? false);
        final linkId = await _db.into(_db.links).insert(
              LinksCompanion.insert(
                url: url,
                normalizedUrl: normalized,
                title: Value(title),
                description: Value(raw['description'] as String?),
                author: Value(raw['author'] as String?),
                thumbnailUrl: Value(thumbnailUrl),
                network: (raw['network'] as String?) ?? 'other',
                folderId: Value(folderId),
                note: Value(raw['note'] as String?),
                isFavorite: Value(raw['isFavorite'] as bool? ?? false),
                isArchived: Value(raw['isArchived'] as bool? ?? false),
                metadataStatus: Value(hasMetadata ? 'done' : 'pending'),
                createdAt: createdAt,
                updatedAt: createdAt,
              ),
            );

        final tagNames = (raw['tags'] as List?)
                ?.whereType<String>()
                .map((t) => t.trim().toLowerCase())
                .where((t) => t.isNotEmpty)
                .toSet() ??
            const <String>{};
        for (final tagName in tagNames) {
          var tagId = tagIdByName[tagName];
          if (tagId == null) {
            tagId = await _db.into(_db.tags).insert(TagsCompanion.insert(name: tagName));
            tagIdByName[tagName] = tagId;
          }
          await _db.into(_db.linkTags).insert(
                LinkTagsCompanion.insert(linkId: linkId, tagId: tagId),
              );
        }

        existingUrls.add(normalized);
        added++;
      }
    });

    return BackupImportResult(added: added, skipped: skipped);
  }
}
