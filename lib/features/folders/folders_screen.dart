import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/utils/folder_icons.dart';
import 'package:save_links/core/widgets/brutal_app_bar.dart';
import 'package:save_links/core/widgets/brutal_box.dart';
import 'package:save_links/core/widgets/brutal_button.dart';
import 'package:save_links/core/widgets/brutal_text_field.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/repositories/folders_repository.dart';
import 'package:save_links/data/repositories/links_repository.dart';
import 'package:save_links/data/repositories/tags_repository.dart';

class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersStreamProvider);
    final linksAsync = ref.watch(linksStreamProvider);
    final tagsAsync = ref.watch(tagsStreamProvider);

    return Scaffold(
      appBar: BrutalAppBar(
        title: 'Colecciones',
        actions: [
          IconButton(
            icon: const Icon(Icons.sell_outlined),
            tooltip: 'Etiquetas',
            onPressed: () => _showTagsManager(context),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nueva colección',
            onPressed: () => _showFolderForm(context),
          ),
        ],
      ),
      body: foldersAsync.when(
        data: (folders) => linksAsync.when(
          data: (links) {
            final counts = <int, int>{};
            for (final link in links) {
              final fid = link.folderId;
              if (fid != null) counts[fid] = (counts[fid] ?? 0) + 1;
            }
            return _FoldersBody(
              folders: folders,
              counts: counts,
              tagsCount: tagsAsync.valueOrNull?.length ?? 0,
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No se pudieron cargar las colecciones.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge))),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No se pudieron cargar las colecciones.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge))),
      ),
    );
  }

  Future<void> _showFolderForm(BuildContext context, {Folder? folder}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _FolderFormDialog(folder: folder),
    );
  }

  Future<void> _showTagsManager(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const _TagsManagerSheet(),
      ),
    );
  }
}

class _FoldersBody extends StatelessWidget {
  const _FoldersBody({required this.folders, required this.counts, required this.tagsCount});

  final List<Folder> folders;
  final Map<int, int> counts;
  final int tagsCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brutal = BrutalTheme.of(context);
    if (folders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BrutalBox(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Crea tu primera colección', style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('Organiza tus links por temas, proyectos o lo que quieras.', style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                BrutalButton(
                  onPressed: () => showDialog<void>(context: context, builder: (_) => const _FolderFormDialog()),
                  child: const Text('Crear colección'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: BrutalBox(
            padding: const EdgeInsets.all(10),
            color: brutal.surface,
            child: Row(
              children: [
                const Icon(Icons.sell_outlined, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text('$tagsCount etiquetas', style: theme.textTheme.bodyMedium)),
                BrutalButton(onPressed: () => _showTagsManager(context), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), child: const Text('Gestionar')),
              ],
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final folder = folders[index];
              final count = counts[folder.id] ?? 0;
              return _FolderCard(folder: folder, count: count);
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showTagsManager(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const _TagsManagerSheet(),
      ),
    );
  }
}

class _FolderCard extends ConsumerWidget {
  const _FolderCard({required this.folder, required this.count});
  final Folder folder;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = Color(folder.colorValue);
    return GestureDetector(
      onTap: () => context.push('/folders/${folder.id}'),
      child: BrutalBox(
        color: color,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                buildFolderIcon(folder.emoji, size: 28, color: Colors.black),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showFolderActions(context, ref),
                  child: Icon(Icons.more_horiz, color: Colors.black87),
                ),
              ],
            ),
            const Spacer(),
            Text(
              folder.name,
              style: theme.textTheme.titleMedium?.copyWith(color: Colors.black),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text('$count links', style: theme.textTheme.labelMedium?.copyWith(color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Future<void> _showFolderActions(BuildContext context, WidgetRef ref) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final brutal = BrutalTheme.of(ctx);
        final theme = Theme.of(ctx);
        Widget btn(String value, String label, {Color? color}) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: BrutalButton(onPressed: () => Navigator.pop(ctx, value), color: color ?? brutal.surface, child: Text(label)),
              ),
            );
        return Padding(
          padding: const EdgeInsets.all(12),
          child: BrutalBox(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(folder.name, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                btn('edit', 'Editar'),
                btn('delete', 'Eliminar', color: const Color(0xFFFF5C5C)),
              ],
            ),
          ),
        );
      },
    );
    if (!context.mounted || action == null) return;
    if (action == 'edit') {
      await showDialog<void>(context: context, builder: (_) => _FolderFormDialog(folder: folder));
    } else if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Eliminar colección'),
          content: Text('¿Eliminar "${folder.name}"? Los links no se borrarán.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
          ],
        ),
      );
      if (confirm == true) {
        await ref.read(foldersRepositoryProvider).delete(folder.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Colección eliminada')));
        }
      }
    }
  }
}

class _FolderFormDialog extends ConsumerStatefulWidget {
  const _FolderFormDialog({this.folder});
  final Folder? folder;

  @override
  ConsumerState<_FolderFormDialog> createState() => _FolderFormDialogState();
}

class _FolderFormDialogState extends ConsumerState<_FolderFormDialog> {
  late final TextEditingController _name;
  late int _colorValue;
  late String _iconKey;
  static const _colors = [0xFFFFD93D, 0xFFFF6B9D, 0xFFA3E635, 0xFF4D96FF, 0xFFFF9F1C, 0xFFB388FF, 0xFF5CE1E6, 0xFFFFFFFF];

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.folder?.name ?? '');
    _colorValue = widget.folder?.colorValue ?? _colors.first;
    _iconKey = widget.folder?.emoji ?? 'folder';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);
    final isEdit = widget.folder != null;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: BrutalBox(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEdit ? 'Editar colección' : 'Nueva colección', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              BrutalTextField(controller: _name, label: 'Nombre'),
              const SizedBox(height: 12),
              Text('Ícono', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: folderIconOptions.length,
                itemBuilder: (context, index) {
                  final opt = folderIconOptions[index];
                  final selected = _iconKey == opt.key;
                  final selectedColor = Color(_colorValue);
                  final bg = selected ? selectedColor : brutal.surface;
                  final fg = selected
                      ? (selectedColor.computeLuminance() > 0.5
                          ? Colors.black
                          : Colors.white)
                      : brutal.ink;
                  return GestureDetector(
                    onTap: () => setState(() => _iconKey = opt.key),
                    child: Container(
                      decoration: BoxDecoration(
                        color: bg,
                        border: Border.all(
                          color: brutal.ink,
                          width: selected ? 3 : 2,
                        ),
                      ),
                      child: Icon(opt.icon, size: 22, color: fg),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Text('Color', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in _colors)
                    GestureDetector(
                      onTap: () => setState(() => _colorValue = c),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Color(c),
                          border: Border.all(color: brutal.ink, width: _colorValue == c ? 3 : 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: BrutalButton(onPressed: () => Navigator.pop(context), color: brutal.surface, child: const Text('Cancelar'))),
                  const SizedBox(width: 8),
                  Expanded(child: BrutalButton(onPressed: _save, child: Text(isEdit ? 'Guardar' : 'Crear'))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final repo = ref.read(foldersRepositoryProvider);
    if (widget.folder == null) {
      await repo.create(name: name, colorValue: _colorValue, emoji: _iconKey);
    } else {
      await repo.update(widget.folder!.copyWith(name: name, colorValue: _colorValue, emoji: Value(_iconKey)));
    }
    if (mounted) Navigator.pop(context);
  }
}

class _TagsManagerSheet extends ConsumerStatefulWidget {
  const _TagsManagerSheet();
  @override
  ConsumerState<_TagsManagerSheet> createState() => _TagsManagerSheetState();
}

class _TagsManagerSheetState extends ConsumerState<_TagsManagerSheet> {
  final _controller = TextEditingController();
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tagsAsync = ref.watch(tagsStreamProvider);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: BrutalBox(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Etiquetas', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: BrutalTextField(controller: _controller, hint: 'Nueva etiqueta')),
                const SizedBox(width: 8),
                BrutalButton(
                  onPressed: () async {
                    final name = _controller.text.trim();
                    if (name.isEmpty) return;
                    await ref.read(tagsRepositoryProvider).getOrCreate(name: name);
                    _controller.clear();
                  },
                  child: const Text('Crear'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            tagsAsync.when(
              data: (tags) => tags.isEmpty
                  ? Text('Sin etiquetas', style: theme.textTheme.bodyMedium)
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: tags.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final tag = tags[index];
                          return Row(
                            children: [
                              Expanded(child: Text(tag.name, style: theme.textTheme.bodyLarge)),
                              IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => ref.read(tagsRepositoryProvider).delete(tag.id)),
                            ],
                          );
                        },
                      ),
                    ),
              loading: () => const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
              error: (e, _) => Text('No se pudieron cargar las etiquetas', style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}
