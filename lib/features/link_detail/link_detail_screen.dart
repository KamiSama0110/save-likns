import 'package:cached_network_image/cached_network_image.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/utils/network_detector.dart';
import 'package:save_links/core/utils/url_utils.dart';
import 'package:save_links/core/widgets/brutal_app_bar.dart';
import 'package:save_links/core/widgets/brutal_box.dart';
import 'package:save_links/core/widgets/brutal_button.dart';
import 'package:save_links/core/widgets/brutal_chip.dart';
import 'package:save_links/core/widgets/brutal_text_field.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/metadata/metadata_provider.dart';
import 'package:save_links/data/repositories/folders_repository.dart';
import 'package:save_links/data/repositories/links_repository.dart';
import 'package:save_links/data/repositories/tags_repository.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class LinkDetailScreen extends ConsumerStatefulWidget {
  const LinkDetailScreen({super.key, required this.linkId});
  final int linkId;

  @override
  ConsumerState<LinkDetailScreen> createState() => _LinkDetailScreenState();
}

class _LinkDetailScreenState extends ConsumerState<LinkDetailScreen> {
  late final TextEditingController _url;
  late final TextEditingController _title;
  late final TextEditingController _note;
  bool _editing = false;
  int? _folderId;
  Set<int> _tagIds = {};

  @override
  void initState() {
    super.initState();
    _url = TextEditingController();
    _title = TextEditingController();
    _note = TextEditingController();
  }

  @override
  void dispose() {
    _url.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _startEditing(Link link, List<Tag> linkTags) {
    setState(() {
      _editing = true;
      _url.text = link.url;
      _title.text = link.title ?? '';
      _note.text = link.note ?? '';
      _folderId = link.folderId;
      _tagIds = linkTags.map((t) => t.id).toSet();
    });
  }

  void _cancelEditing() {
    setState(() => _editing = false);
  }

  Future<void> _save(Link link) async {
    final repo = ref.read(linksRepositoryProvider);
    final title = _title.text.trim();
    final note = _note.text.trim();
    final url = _url.text.trim();
    final normalizedUrl = normalizeUrl(url);
    if (url.isEmpty || Uri.tryParse(url)?.host.isEmpty == true) {
      _feedback('Ingresa un link válido');
      return;
    }
    try {
      final existing = await repo.getByNormalizedUrl(normalizedUrl);
      if (existing != null && existing.id != link.id) {
        _feedback('Ese link ya existe en otro registro');
        return;
      }
      final network = SocialNetwork.fromUrl(url).name;
      await repo.update(link.copyWith(
        url: url,
        normalizedUrl: normalizedUrl,
        network: network,
        title: Value(title.isEmpty ? null : title),
        note: Value(note.isEmpty ? null : note),
        folderId: Value(_folderId),
        updatedAt: DateTime.now(),
      ));
      await repo.replaceTagsForLink(link.id, _tagIds.toList());
      if (!mounted) return;
      setState(() => _editing = false);
      _feedback('Cambios guardados');
    } catch (_) {
      _feedback('No se pudieron guardar los cambios');
    }
  }

  void _feedback(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final linkAsync = ref.watch(_linkProvider(widget.linkId));
    final tagsAsync = ref.watch(tagsStreamProvider);
    final foldersAsync = ref.watch(foldersStreamProvider);
    final linkTagsAsync = ref.watch(_linkTagsProvider(widget.linkId));

    return linkAsync.when(
      data: (link) {
        if (link == null) {
          return Scaffold(
            appBar: BrutalAppBar(
              title: 'Link',
              leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
            ),
            body: const Center(child: Text('Link no encontrado')),
          );
        }
        final linkTags = linkTagsAsync.valueOrNull ?? const <Tag>[];
        return _buildContent(
          context,
          link,
          foldersAsync.valueOrNull ?? const [],
          tagsAsync.valueOrNull ?? const [],
          linkTags,
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: BrutalAppBar(title: 'Link', leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop())),
        body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No se pudo cargar el link.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge))),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Link link, List<Folder> folders, List<Tag> allTags, List<Tag> linkTags) {
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);
    final net = SocialNetwork.values.byName(link.network);
    final fmt = DateFormat('d MMM y HH:mm', 'es');
    final folderName = folders.where((f) => f.id == link.folderId).firstOrNull?.name;

    return Scaffold(
      appBar: BrutalAppBar(
        title: 'Detalle',
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        actions: [
          IconButton(
            icon: Icon(link.isFavorite ? Icons.favorite : Icons.favorite_border),
            tooltip: link.isFavorite ? 'Quitar de favoritos' : 'Añadir a favoritos',
            onPressed: () async {
              await ref.read(linksRepositoryProvider).setFavorite(link.id, isFavorite: !link.isFavorite);
              _feedback(link.isFavorite ? 'Quitado de favoritos' : 'Añadido a favoritos');
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          BrutalBox(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cover(brutal, net, link),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BrutalChip(label: net.label, color: net.color, selected: false),
                      const SizedBox(height: 10),
                      Text(
                        link.title?.isNotEmpty == true ? link.title! : link.url,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(link.url, style: theme.textTheme.labelMedium),
                      const SizedBox(height: 8),
                      _InfoRow(label: 'Carpeta', value: folderName ?? 'Sin carpeta'),
                      _InfoRow(label: 'Etiquetas', value: linkTags.isEmpty ? 'Sin etiquetas' : linkTags.map((t) => t.name).join(', ')),
                      _InfoRow(label: 'Nota', value: link.note?.isNotEmpty == true ? link.note! : 'Sin nota'),
                      _InfoRow(label: 'Creado', value: fmt.format(link.createdAt)),
                      _InfoRow(label: 'Actualizado', value: fmt.format(link.updatedAt)),
                      _InfoRow(label: 'Vista previa', value: _previewStatusLabel(link.metadataStatus)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_editing) ...[
            BrutalBox(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Editar link', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  BrutalTextField(controller: _url, label: 'Link', hint: 'https://...'),
                  const SizedBox(height: 10),
                  BrutalTextField(controller: _title, label: 'Título', hint: link.url),
                  const SizedBox(height: 10),
                  Text('Carpeta', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: [
                      BrutalChip(label: 'Sin carpeta', selected: _folderId == null, onTap: () => setState(() => _folderId = null)),
                      for (final f in folders)
                        BrutalChip(label: f.name, selected: _folderId == f.id, onTap: () => setState(() => _folderId = f.id)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('Etiquetas', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: [
                      if (allTags.isEmpty)
                        Text('No hay etiquetas creadas', style: theme.textTheme.bodySmall)
                      else
                        for (final t in allTags)
                          BrutalChip(
                            label: t.name,
                            selected: _tagIds.contains(t.id),
                            onTap: () => setState(() {
                              _tagIds.contains(t.id) ? _tagIds.remove(t.id) : _tagIds.add(t.id);
                            }),
                          ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BrutalTextField(controller: _note, label: 'Nota', hint: 'Añade una nota', maxLines: 4),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: BrutalButton(onPressed: _cancelEditing, color: brutal.surface, expand: true, child: const Text('Cancelar'))),
                      const SizedBox(width: 8),
                      Expanded(child: BrutalButton(onPressed: () => _save(link), expand: true, child: const Text('Guardar'))),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            BrutalBox(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Acciones', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 3.2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      BrutalButton(onPressed: () => _open(link.url), expand: true, child: const Text('Abrir')),
                      BrutalButton(onPressed: () => _copy(link.url), color: brutal.surface, expand: true, child: const Text('Copiar')),
                      BrutalButton(onPressed: () { Share.share(link.url); _feedback('Compartiendo link'); }, color: brutal.surface, expand: true, child: const Text('Compartir')),
                      BrutalButton(
                        onPressed: () async {
                          try {
                            await ref.read(linksRepositoryProvider).setFavorite(link.id, isFavorite: !link.isFavorite);
                            _feedback(link.isFavorite ? 'Quitado de favoritos' : 'Añadido a favoritos');
                          } catch (_) {
                            _feedback('No se pudo actualizar favorito');
                          }
                        },
                        color: brutal.surface,
                        expand: true,
                        child: Text(link.isFavorite ? 'Quitar favorito' : 'Favorito'),
                      ),
                      BrutalButton(
                        onPressed: () async {
                          try {
                            await ref.read(linksRepositoryProvider).setArchived(link.id, isArchived: !link.isArchived);
                            _feedback(link.isArchived ? 'Desarchivado' : 'Archivado');
                          } catch (_) {
                            _feedback('No se pudo actualizar el archivo');
                          }
                        },
                        color: brutal.surface,
                        expand: true,
                        child: Text(link.isArchived ? 'Desarchivar' : 'Archivar'),
                      ),
                      BrutalButton(
                        onPressed: () async {
                          try {
                            await ref.read(linksRepositoryProvider).updateFields(link.id, const LinksCompanion(metadataStatus: Value('pending')));
                            // ignore: discarded_futures
                            fetchAndStoreMetadata(
                              service: ref.read(metadataServiceProvider),
                              repo: ref.read(linksRepositoryProvider),
                              linkId: link.id,
                              url: link.url,
                            );
                            _feedback('Reintentando metadatos...');
                          } catch (_) {
                            _feedback('No se pudo reintentar metadatos');
                          }
                        },
                        color: brutal.surface,
                        expand: true,
                        child: const Text('Reintentar'),
                      ),
                      BrutalButton(onPressed: () => _startEditing(link, linkTags), expand: true, child: const Text('Editar')),
                      BrutalButton(onPressed: () => _delete(link), color: const Color(0xFFFF5C5C), expand: true, child: const Text('Eliminar')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cover(BrutalTheme brutal, SocialNetwork net, Link link) {
    final thumb = link.thumbnailUrl;
    final Widget content;
    if (thumb != null && thumb.isNotEmpty) {
      content = CachedNetworkImage(
        imageUrl: thumb,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => _coverLoading(brutal, net),
        errorWidget: (_, _, _) => _coverFallback(brutal, net, link),
      );
    } else if (link.metadataStatus == 'pending') {
      content = _coverLoading(brutal, net);
    } else {
      content = _coverFallback(brutal, net, link);
    }
    return GestureDetector(
      onTap: () => _open(link.url),
      child: ClipRRect(borderRadius: brutal.borderRadius, child: content),
    );
  }

  Widget _coverLoading(BrutalTheme brutal, SocialNetwork net) {
    return Container(
      height: 220,
      width: double.infinity,
      color: net.color.withValues(alpha: 0.35),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3, color: brutal.ink),
          ),
          const SizedBox(height: 10),
          Text(
            'Cargando vista previa…',
            style: TextStyle(color: brutal.ink, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _coverFallback(BrutalTheme brutal, SocialNetwork net, Link link) {
    final host = (Uri.tryParse(link.url)?.host ?? '').replaceFirst('www.', '');
    return Container(
      height: 160,
      width: double.infinity,
      color: net.color,
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            net.icon,
            style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: brutal.ink),
          ),
          const SizedBox(height: 8),
          Text(
            host,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: brutal.ink),
          ),
          const SizedBox(height: 2),
          Text(
            'Sin vista previa',
            style: TextStyle(fontSize: 12, color: brutal.ink.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }

  String _previewStatusLabel(String status) {
    switch (status) {
      case 'done':
        return 'Lista';
      case 'pending':
        return 'Obteniendo…';
      default:
        return 'No disponible (puedes reintentar)';
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) { _feedback('URL inválida'); return; }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) _feedback('No se pudo abrir el link');
  }

  Future<void> _copy(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    _feedback('Link copiado');
  }

  Future<void> _delete(Link link) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar link'),
        content: const Text('¿Seguro que quieres eliminar este link?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref.read(linksRepositoryProvider).delete(link.id);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      _feedback('No se pudo eliminar el link');
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodyMedium,
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

final _linkProvider = StreamProvider.family<Link?, int>((ref, id) {
  return ref.watch(linksRepositoryProvider).watchById(id);
});

final _linkTagsProvider = StreamProvider.family<List<Tag>, int>((ref, id) {
  return ref.watch(linksRepositoryProvider).watchTagsForLink(id);
});
