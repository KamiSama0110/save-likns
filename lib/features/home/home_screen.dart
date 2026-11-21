import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/utils/network_detector.dart';
import 'package:save_links/core/widgets/brutal_app_bar.dart';
import 'package:save_links/core/widgets/brutal_box.dart';
import 'package:save_links/core/widgets/brutal_button.dart';
import 'package:save_links/core/widgets/brutal_card.dart';
import 'package:save_links/core/widgets/brutal_chip.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/repositories/links_repository.dart';
import 'package:save_links/features/quick_save/quick_save_sheet.dart';
import 'package:save_links/features/settings/settings_provider.dart';

enum _HomeFilter { all, favorites, archived }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _HomeFilter _filter = _HomeFilter.all;
  SocialNetwork? _networkFilter;
  bool _gridView = false;
  SortMode _sort = SortMode.newest;
  bool _initializedFromSettings = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromSettings) return;
    final settings = ref.read(settingsProvider);
    _gridView = settings.defaultView == HomeViewMode.grid;
    _sort = settings.defaultSort;
    _initializedFromSettings = true;
  }

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final linksAsync = ref.watch(linksStreamProvider);

    return Scaffold(
      appBar: BrutalAppBar(
        title: 'Inicio',
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Buscar',
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(_gridView ? Icons.view_list : Icons.grid_view),
            tooltip: _gridView ? 'Vista lista' : 'Vista cuadrícula',
            onPressed: () => setState(() => _gridView = !_gridView),
          ),
        ],
      ),
      body: linksAsync.when(
        data: (links) => _buildBody(context, brutal, links),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: _BrutalFab(
        onPressed: () => QuickSaveSheet.show(context),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, BrutalTheme brutal, List<Link> links) {
    final networksPresent = <SocialNetwork>{
      for (final link in links) SocialNetwork.values.byName(link.network),
    }.toList()
      ..sort((a, b) => a.label.compareTo(b.label));

    var filtered = links.where((link) {
      switch (_filter) {
        case _HomeFilter.all:
          if (link.isArchived) return false;
          break;
        case _HomeFilter.favorites:
          if (!link.isFavorite || link.isArchived) return false;
          break;
        case _HomeFilter.archived:
          if (!link.isArchived) return false;
          break;
      }
      if (_networkFilter != null && link.network != _networkFilter!.name) {
        return false;
      }
      return true;
    }).toList();
    filtered.sort((a, b) {
      switch (_sort) {
        case SortMode.newest:
          return b.createdAt.compareTo(a.createdAt);
        case SortMode.oldest:
          return a.createdAt.compareTo(b.createdAt);
        case SortMode.title:
          final at = (a.title ?? a.url).toLowerCase();
          final bt = (b.title ?? b.url).toLowerCase();
          return at.compareTo(bt);
        case SortMode.network:
          return a.network.compareTo(b.network);
      }
    });

    return Column(
      children: [
        SizedBox(
          height: 54,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            children: [
              BrutalChip(
                label: 'Todos',
                selected: _filter == _HomeFilter.all && _networkFilter == null,
                onTap: () => setState(() {
                  _filter = _HomeFilter.all;
                  _networkFilter = null;
                }),
              ),
              const SizedBox(width: 8),
              for (final net in networksPresent) ...[
                BrutalChip(
                  label: net.label,
                  color: net.color,
                  selected: _networkFilter == net,
                  onTap: () => setState(() {
                    _networkFilter = _networkFilter == net ? null : net;
                    if (_networkFilter != null) _filter = _HomeFilter.all;
                  }),
                ),
                const SizedBox(width: 8),
              ],
              BrutalChip(
                label: 'Favoritos',
                selected: _filter == _HomeFilter.favorites,
                onTap: () => setState(() {
                  _filter = _filter == _HomeFilter.favorites
                      ? _HomeFilter.all
                      : _HomeFilter.favorites;
                  _networkFilter = null;
                }),
              ),
              const SizedBox(width: 8),
              BrutalChip(
                label: 'Archivados',
                selected: _filter == _HomeFilter.archived,
                onTap: () => setState(() {
                  _filter = _filter == _HomeFilter.archived
                      ? _HomeFilter.all
                      : _HomeFilter.archived;
                  _networkFilter = null;
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? _EmptyState(filter: _filter)
              : _gridView
                  ? _LinksGrid(links: filtered)
                  : _LinksList(links: filtered),
        ),
      ],
    );
  }
}

class _LinksList extends StatelessWidget {
  const _LinksList({required this.links});
  final List<Link> links;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
      itemCount: links.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _LinkTile(link: links[index]),
    );
  }
}

class _LinksGrid extends StatelessWidget {
  const _LinksGrid({required this.links});
  final List<Link> links;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemCount: links.length,
      itemBuilder: (context, index) => _LinkTile(link: links[index]),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.link});
  final Link link;

  @override
  Widget build(BuildContext context) {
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
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});
  final _HomeFilter filter;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);
    final text = switch (filter) {
      _HomeFilter.archived => 'No hay links archivados',
      _HomeFilter.favorites => 'Aún no tienes favoritos',
      _HomeFilter.all => 'Guarda tu primer link',
    };
    final sub = switch (filter) {
      _HomeFilter.all => 'Toca + para pegar un link o compártelo desde otra app.',
      _ => 'Cuando guardes alguno aparecerá aquí.',
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: BrutalBox(
          padding: const EdgeInsets.all(20),
          color: brutal.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(sub, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
              if (filter == _HomeFilter.all) ...[
                const SizedBox(height: 16),
                BrutalButton(
                  onPressed: () => QuickSaveSheet.show(context),
                  child: const Text('Añadir link'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BrutalFab extends StatelessWidget {
  const _BrutalFab({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: brutal.boxDecoration(color: brutal.accent),
        child: Icon(Icons.add, color: brutal.ink, size: 32),
      ),
    );
  }
}
