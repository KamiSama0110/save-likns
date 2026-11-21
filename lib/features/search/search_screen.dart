import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/utils/network_detector.dart';
import 'package:save_links/core/widgets/brutal_app_bar.dart';
import 'package:save_links/core/widgets/brutal_box.dart';
import 'package:save_links/core/widgets/brutal_card.dart';
import 'package:save_links/core/widgets/brutal_chip.dart';
import 'package:save_links/core/widgets/brutal_text_field.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/database/database_provider.dart';
import 'package:save_links/data/repositories/folders_repository.dart';
import 'package:save_links/data/repositories/links_repository.dart';
import 'package:save_links/data/repositories/tags_repository.dart';

enum _SortMode { newest, oldest, title, network }

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  String _query = '';
  final Set<String> _networks = {};
  int? _folderId;
  final Set<int> _tagIds = {};
  bool _favoritesOnly = false;
  bool _includeArchived = false;
  DateTimeRange? _dateRange;
  _SortMode _sort = _SortMode.newest;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final linksAsync = ref.watch(linksStreamProvider);
    final foldersAsync = ref.watch(foldersStreamProvider);
    final tagsAsync = ref.watch(tagsStreamProvider);

    return Scaffold(
      appBar: const BrutalAppBar(title: 'Buscar'),
      body: linksAsync.when(
        data: (allLinks) {
          final folders = foldersAsync.valueOrNull ?? const <Folder>[];
          final tags = tagsAsync.valueOrNull ?? const <Tag>[];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: BrutalTextField(
                  controller: _queryController,
                  hint: 'Buscar por título, nota, autor, url o etiqueta...',
                  onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                ),
              ),
              _FiltersBar(
                networks: _networks,
                folderId: _folderId,
                tagIds: _tagIds,
                favoritesOnly: _favoritesOnly,
                includeArchived: _includeArchived,
                dateRange: _dateRange,
                sort: _sort,
                folders: folders,
                tags: tags,
                onNetworks: (v) => setState(() => _networks..clear()..addAll(v)),
                onFolder: (v) => setState(() => _folderId = v),
                onTags: (v) => setState(() => _tagIds..clear()..addAll(v)),
                onFavorites: (v) => setState(() => _favoritesOnly = v),
                onArchived: (v) => setState(() => _includeArchived = v),
                onDateRange: (v) => setState(() => _dateRange = v),
                onSort: (v) => setState(() => _sort = v),
                onClearAll: () => setState(() {
                  _queryController.clear();
                  _query = '';
                  _networks.clear();
                  _folderId = null;
                  _tagIds.clear();
                  _favoritesOnly = false;
                  _includeArchived = false;
                  _dateRange = null;
                  _sort = _SortMode.newest;
                }),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: _SearchResults(
                  allLinks: allLinks,
                  query: _query,
                  networks: _networks,
                  folderId: _folderId,
                  tagIds: _tagIds,
                  favoritesOnly: _favoritesOnly,
                  includeArchived: _includeArchived,
                  dateRange: _dateRange,
                  sort: _sort,
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _FiltersBar extends StatelessWidget {
  const _FiltersBar({
    required this.networks,
    required this.folderId,
    required this.tagIds,
    required this.favoritesOnly,
    required this.includeArchived,
    required this.dateRange,
    required this.sort,
    required this.folders,
    required this.tags,
    required this.onNetworks,
    required this.onFolder,
    required this.onTags,
    required this.onFavorites,
    required this.onArchived,
    required this.onDateRange,
    required this.onSort,
    required this.onClearAll,
  });

  final Set<String> networks;
  final int? folderId;
  final Set<int> tagIds;
  final bool favoritesOnly;
  final bool includeArchived;
  final DateTimeRange? dateRange;
  final _SortMode sort;
  final List<Folder> folders;
  final List<Tag> tags;
  final ValueChanged<Set<String>> onNetworks;
  final ValueChanged<int?> onFolder;
  final ValueChanged<Set<int>> onTags;
  final ValueChanged<bool> onFavorites;
  final ValueChanged<bool> onArchived;
  final ValueChanged<DateTimeRange?> onDateRange;
  final ValueChanged<_SortMode> onSort;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = <Widget>[];

    for (final n in networks) {
      final net = SocialNetwork.values.byName(n);
      active.add(_ActiveChip(label: net.label, onRemove: () => onNetworks({...networks}..remove(n))));
    }
    if (folderId != null) {
      final folder = folders.where((f) => f.id == folderId).firstOrNull;
      active.add(_ActiveChip(label: folder?.name ?? 'Carpeta', onRemove: () => onFolder(null)));
    }
    for (final id in tagIds) {
      final tag = tags.where((t) => t.id == id).firstOrNull;
      active.add(_ActiveChip(label: '#${tag?.name ?? id}', onRemove: () => onTags({...tagIds}..remove(id))));
    }
    if (favoritesOnly) active.add(_ActiveChip(label: 'Favoritos', onRemove: () => onFavorites(false)));
    if (includeArchived) active.add(_ActiveChip(label: 'Incluye archivados', onRemove: () => onArchived(false)));
    if (dateRange != null) {
      final fmt = DateFormat('d/M');
      active.add(_ActiveChip(label: '${fmt.format(dateRange!.start)}-${fmt.format(dateRange!.end)}', onRemove: () => onDateRange(null)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              BrutalChip(label: 'Favoritos', selected: favoritesOnly, onTap: () => onFavorites(!favoritesOnly)),
              const SizedBox(width: 8),
              BrutalChip(label: 'Archivados', selected: includeArchived, onTap: () => onArchived(!includeArchived)),
              const SizedBox(width: 8),
              BrutalChip(label: 'Red', onTap: () => _pickNetworks(context)),
              const SizedBox(width: 8),
              BrutalChip(label: 'Carpeta', onTap: () => _pickFolder(context)),
              const SizedBox(width: 8),
              BrutalChip(label: 'Etiquetas', onTap: () => _pickTags(context)),
              const SizedBox(width: 8),
              BrutalChip(label: 'Fechas', onTap: () => _pickDateRange(context)),
              const SizedBox(width: 8),
              BrutalChip(label: _sortLabel(sort), onTap: () => _pickSort(context)),
            ],
          ),
        ),
        if (active.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...active,
                GestureDetector(
                  onTap: onClearAll,
                  child: Text('Limpiar', style: theme.textTheme.labelMedium?.copyWith(decoration: TextDecoration.underline)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  String _sortLabel(_SortMode s) => switch (s) {
        _SortMode.newest => 'Más recientes',
        _SortMode.oldest => 'Más antiguos',
        _SortMode.title => 'A–Z',
        _SortMode.network => 'Por red',
      };

  Future<void> _pickNetworks(BuildContext context) async {
    final selected = {...networks};
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
        return AlertDialog(
          title: const Text('Redes'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final n in SocialNetwork.values)
                  CheckboxListTile(
                    value: selected.contains(n.name),
                    title: Text(n.label),
                    onChanged: (v) => setD(() => v == true ? selected.add(n.name) : selected.remove(n.name)),
                  ),
              ],
            ),
          ),
          actions: [TextButton(onPressed: () { onNetworks(selected); Navigator.pop(ctx); }, child: const Text('Aplicar'))],
        );
      }),
    );
  }

  Future<void> _pickFolder(BuildContext context) async {
    final id = await showDialog<int?>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Carpeta'),
        children: [
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, -1), child: const Text('Todas')),
          for (final f in folders)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, f.id), child: Text(f.name)),
        ],
      ),
    );
    if (id == null) return;
    onFolder(id == -1 ? null : id);
  }

  Future<void> _pickTags(BuildContext context) async {
    final selected = {...tagIds};
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setD) {
        return AlertDialog(
          title: const Text('Etiquetas'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final t in tags)
                  CheckboxListTile(
                    value: selected.contains(t.id),
                    title: Text(t.name),
                    onChanged: (v) => setD(() => v == true ? selected.add(t.id) : selected.remove(t.id)),
                  ),
              ],
            ),
          ),
          actions: [TextButton(onPressed: () { onTags(selected); Navigator.pop(ctx); }, child: const Text('Aplicar'))],
        );
      }),
    );
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
      initialDateRange: dateRange,
    );
    if (picked != null) onDateRange(picked);
  }

  Future<void> _pickSort(BuildContext context) async {
    final picked = await showDialog<_SortMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Ordenar por'),
        children: [
          for (final s in _SortMode.values)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, s), child: Text(_sortLabel(s))),
        ],
      ),
    );
    if (picked != null) onSort(picked);
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onRemove});
  final String label;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: brutal.boxDecoration(color: brutal.accent, shadowOffsetOverride: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: brutal.ink)),
          const SizedBox(width: 4),
          GestureDetector(onTap: onRemove, child: Icon(Icons.close, size: 14, color: brutal.ink)),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({
    required this.allLinks,
    required this.query,
    required this.networks,
    required this.folderId,
    required this.tagIds,
    required this.favoritesOnly,
    required this.includeArchived,
    required this.dateRange,
    required this.sort,
  });

  final List<Link> allLinks;
  final String query;
  final Set<String> networks;
  final int? folderId;
  final Set<int> tagIds;
  final bool favoritesOnly;
  final bool includeArchived;
  final DateTimeRange? dateRange;
  final _SortMode sort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsByLinkAsync = ref.watch(_linkTagMapProvider);
    final tagNamesById = {for (final t in ref.watch(tagsStreamProvider).valueOrNull ?? const <Tag>[]) t.id: t.name};
    final tagMap = tagsByLinkAsync.valueOrNull ?? const <int, List<int>>{};

    var filtered = allLinks.where((l) {
      if (!includeArchived && l.isArchived) return false;
      if (favoritesOnly && !l.isFavorite) return false;
      if (networks.isNotEmpty && !networks.contains(l.network)) return false;
      if (folderId != null && l.folderId != folderId) return false;
      if (tagIds.isNotEmpty) {
        final lt = tagMap[l.id] ?? const <int>[];
        if (!tagIds.every(lt.contains)) return false;
      }
      if (dateRange != null) {
        final d = l.createdAt;
        if (d.isBefore(dateRange!.start) || d.isAfter(dateRange!.end.add(const Duration(days: 1)))) return false;
      }
      if (query.isNotEmpty) {
        final tagNames = (tagMap[l.id] ?? const <int>[]).map((id) => tagNamesById[id] ?? '').join(' ');
        final haystack = '${l.title ?? ''} ${l.description ?? ''} ${l.author ?? ''} ${l.note ?? ''} ${l.url} $tagNames'.toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (sort) {
        case _SortMode.newest:
          return b.createdAt.compareTo(a.createdAt);
        case _SortMode.oldest:
          return a.createdAt.compareTo(b.createdAt);
        case _SortMode.title:
          return (a.title ?? a.url).toLowerCase().compareTo((b.title ?? b.url).toLowerCase());
        case _SortMode.network:
          final c = a.network.compareTo(b.network);
          return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
      }
    });

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BrutalBox(
            padding: const EdgeInsets.all(20),
            child: Text('No encontré links con esos filtros.', style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: filtered.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final link = filtered[index];
        final net = SocialNetwork.values.byName(link.network);
        final date = DateFormat('d MMM y', 'es').format(link.createdAt);
        return BrutalCard(
          title: link.title ?? link.url,
          url: link.url,
          networkLabel: net.label.toLowerCase(),
          networkColor: net.color,
          dateLabel: date,
          onTap: () => context.push('/home/link/${link.id}'),
        );
      },
    );
  }
}

final _linkTagMapProvider = StreamProvider<Map<int, List<int>>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final query = db.select(db.linkTags);
  return query.watch().map((rows) {
    final map = <int, List<int>>{};
    for (final row in rows) {
      map.putIfAbsent(row.linkId, () => []).add(row.tagId);
    }
    return map;
  });
});
