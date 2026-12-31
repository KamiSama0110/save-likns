import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/utils/network_detector.dart';
import 'package:save_links/core/utils/url_utils.dart';
import 'package:save_links/core/widgets/brutal_bottom_sheet.dart';
import 'package:save_links/core/widgets/brutal_button.dart';
import 'package:save_links/core/widgets/brutal_chip.dart';
import 'package:save_links/core/widgets/brutal_text_field.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/metadata/metadata_provider.dart';
import 'package:save_links/data/repositories/folders_repository.dart';
import 'package:save_links/data/repositories/links_repository.dart';
import 'package:save_links/data/repositories/tags_repository.dart';

class QuickSaveSheet extends ConsumerStatefulWidget {
  const QuickSaveSheet({super.key, this.initialText});

  final String? initialText;

  static Future<void> show(BuildContext context, {String? initialText}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: QuickSaveSheet(initialText: initialText),
      ),
    );
  }

  @override
  ConsumerState<QuickSaveSheet> createState() => _QuickSaveSheetState();
}

class _QuickSaveSheetState extends ConsumerState<QuickSaveSheet> {
  late final TextEditingController _urlController;
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _newTagController;

  int? _selectedFolderId;
  final Set<int> _selectedTagIds = {};
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialText ?? '';
    final extracted = extractUrl(initial) ?? initial.trim();
    _urlController = TextEditingController(text: extracted);
    _titleController = TextEditingController();
    _noteController = TextEditingController();
    _newTagController = TextEditingController();
    _urlController.addListener(_onUrlChanged);
  }

  @override
  void dispose() {
    _urlController.removeListener(_onUrlChanged);
    _urlController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    _newTagController.dispose();
    super.dispose();
  }

  void _onUrlChanged() {
    setState(() {
      _error = null;
    });
  }

  String get _currentUrl => _urlController.text.trim();

  SocialNetwork get _detectedNetwork {
    final url = extractUrl(_currentUrl) ?? _currentUrl;
    if (url.isEmpty) return SocialNetwork.other;
    return SocialNetwork.fromUrl(url);
  }

  Future<void> _save({bool force = false}) async {
    final raw = _currentUrl;
    final url = extractUrl(raw) ?? raw;
    if (url.isEmpty || Uri.tryParse(url)?.host.isEmpty == true) {
      setState(() => _error = 'Pega un link válido.');
      return;
    }

    final normalized = normalizeUrl(url);
    final linksRepo = ref.read(linksRepositoryProvider);

    if (!force) {
      final existing = await linksRepo.getByNormalizedUrl(normalized);
      if (existing != null && mounted) {
        await _showDuplicateDialog(existing, normalizedUrl: normalized, url: url);
        return;
      }
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final now = DateTime.now();
      final network = SocialNetwork.fromUrl(url);
      final title = _titleController.text.trim();
      final note = _noteController.text.trim();

      final id = await linksRepo.create(
        LinksCompanion.insert(
          url: url,
          normalizedUrl: normalized,
          title: Value(title.isEmpty ? null : title),
          network: network.name,
          folderId: Value(_selectedFolderId),
          note: Value(note.isEmpty ? null : note),
          metadataStatus: const Value('pending'),
          createdAt: now,
          updatedAt: now,
        ),
      );

      if (_selectedTagIds.isNotEmpty) {
        await linksRepo.replaceTagsForLink(id, _selectedTagIds.toList());
      }

      // Background metadata fetch; never blocks save flow.
      // ignore: discarded_futures
      fetchAndStoreMetadata(
        service: ref.read(metadataServiceProvider),
        repo: linksRepo,
        linkId: id,
        url: url,
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'No se pudo guardar el link.';
      });
    }
  }

  Future<void> _showDuplicateDialog(
    Link existing, {
    required String normalizedUrl,
    required String url,
  }) async {
    final result = await showDialog<_DuplicateAction>(
      context: context,
      builder: (context) => _DuplicateDialog(existing: existing),
    );
    if (!mounted || result == null) return;

    if (result == _DuplicateAction.openExisting) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Este link ya estaba guardado.')),
      );
      return;
    }

    if (result == _DuplicateAction.saveAnyway) {
      await _saveAnywayUpdate(existing);
    }
  }

  Future<void> _saveAnywayUpdate(Link existing) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final linksRepo = ref.read(linksRepositoryProvider);
      final title = _titleController.text.trim();
      final note = _noteController.text.trim();
      await linksRepo.update(
        existing.copyWith(
          title: Value(title.isEmpty ? existing.title : title),
          folderId: Value(_selectedFolderId),
          note: Value(note.isEmpty ? existing.note : note),
          updatedAt: DateTime.now(),
        ),
      );
      if (_selectedTagIds.isNotEmpty) {
        await linksRepo.replaceTagsForLink(existing.id, _selectedTagIds.toList());
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'No se pudo actualizar el link.';
      });
    }
  }

  Future<void> _createTag() async {
    final name = _newTagController.text.trim().toLowerCase();
    if (name.isEmpty) return;
    final tag = await ref.read(tagsRepositoryProvider).getOrCreate(name: name);
    if (!mounted) return;
    setState(() {
      _selectedTagIds.add(tag.id);
      _newTagController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foldersAsync = ref.watch(foldersStreamProvider);
    final tagsAsync = ref.watch(tagsStreamProvider);
    final network = _detectedNetwork;

    return SingleChildScrollView(
      child: BrutalBottomSheet(
        title: 'Guardado rápido',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            BrutalTextField(
              controller: _urlController,
              label: 'Link',
              hint: 'https://...',
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Red detectada:', style: theme.textTheme.bodySmall),
                const SizedBox(width: 8),
                BrutalChip(
                  label: network.label,
                  color: network.color,
                  selected: false,
                ),
              ],
            ),
            const SizedBox(height: 12),
            BrutalTextField(
              controller: _titleController,
              label: 'Título (opcional)',
              hint: 'Se rellena después',
            ),
            const SizedBox(height: 12),
            Text('Carpeta', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            foldersAsync.when(
              data: (folders) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  BrutalChip(
                    label: 'Sin carpeta',
                    selected: _selectedFolderId == null,
                    onTap: () => setState(() => _selectedFolderId = null),
                  ),
                  for (final folder in folders)
                    BrutalChip(
                      label: folder.name,
                      selected: _selectedFolderId == folder.id,
                      onTap: () => setState(() => _selectedFolderId = folder.id),
                    ),
                ],
              ),
              loading: () => const SizedBox(height: 32),
              error: (e, _) => Text('No se pudieron cargar las carpetas', style: theme.textTheme.bodySmall),
            ),
            const SizedBox(height: 12),
            Text('Etiquetas', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            tagsAsync.when(
              data: (tags) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in tags)
                    BrutalChip(
                      label: tag.name,
                      selected: _selectedTagIds.contains(tag.id),
                      onTap: () => setState(() {
                        if (_selectedTagIds.contains(tag.id)) {
                          _selectedTagIds.remove(tag.id);
                        } else {
                          _selectedTagIds.add(tag.id);
                        }
                      }),
                    ),
                ],
              ),
              loading: () => const SizedBox(height: 32),
              error: (e, _) => Text('No se pudieron cargar las etiquetas', style: theme.textTheme.bodySmall),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: BrutalTextField(
                    controller: _newTagController,
                    hint: 'Nueva etiqueta',
                  ),
                ),
                const SizedBox(width: 8),
                BrutalButton(
                  onPressed: _createTag,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: const Text('Crear'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            BrutalTextField(
              controller: _noteController,
              label: 'Nota (opcional)',
              hint: 'Añade una nota',
              maxLines: 3,
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFFFF5C5C),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: BrutalButton(
                onPressed: _saving ? null : () => _save(),
                child: Text(_saving ? 'Guardando...' : 'Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _DuplicateAction { openExisting, saveAnyway }

class _DuplicateDialog extends StatelessWidget {
  const _DuplicateDialog({required this.existing});

  final Link existing;

  @override
  Widget build(BuildContext context) {
    final brutal = Theme.of(context).extension<BrutalTheme>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? BrutalTheme.dark()
            : BrutalTheme.light());
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: brutal.boxDecoration(color: brutal.surface),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ya lo tenías guardado', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              existing.title ?? existing.url,
              style: theme.textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: BrutalButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_DuplicateAction.openExisting),
                    color: brutal.surface,
                    child: const Text('Abrir existente'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BrutalButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_DuplicateAction.saveAnyway),
                    child: const Text('Guardar de todas formas'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
