import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/theme/brutal_tokens.dart';
import 'package:save_links/core/widgets/brutal_app_bar.dart';
import 'package:save_links/core/widgets/brutal_box.dart';
import 'package:save_links/core/widgets/brutal_button.dart';
import 'package:save_links/core/widgets/brutal_chip.dart';
import 'package:save_links/data/backup/backup_provider.dart';
import 'package:save_links/features/settings/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final service = ref.read(backupServiceProvider);
      final json = await service.exportJsonString();
      final bytes = utf8.encode(json);
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Guardar backup',
        fileName: service.defaultBackupFileName(),
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: bytes,
      );
      if (path == null) return;
      // On some platforms saveFile returns a path but doesn't write bytes.
      final file = File(path);
      if (!await file.exists() || await file.length() == 0) {
        await file.writeAsBytes(bytes);
      }
      messenger.showSnackBar(const SnackBar(content: Text('Backup guardado')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('No se pudo exportar el backup')));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      final path = picked?.files.single.path;
      if (path == null) return;
      final content = await File(path).readAsString();
      final result = await ref.read(backupServiceProvider).importFromJsonString(content);
      messenger.showSnackBar(SnackBar(content: Text('${result.added} añadidos, ${result.skipped} omitidos')));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('No se pudo importar el backup. Verifica el archivo.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final brutal = BrutalTheme.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const BrutalAppBar(title: 'Ajustes'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          _Section(
            title: 'Tema',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                BrutalChip(label: 'Sistema', selected: settings.themeMode == ThemeMode.system, onTap: () => notifier.setThemeMode(ThemeMode.system)),
                BrutalChip(label: 'Claro', selected: settings.themeMode == ThemeMode.light, onTap: () => notifier.setThemeMode(ThemeMode.light)),
                BrutalChip(label: 'Oscuro', selected: settings.themeMode == ThemeMode.dark, onTap: () => notifier.setThemeMode(ThemeMode.dark)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Color de acento',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final color in BrutalTokens.palette)
                  GestureDetector(
                    onTap: () => notifier.setAccentColor(color),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: color,
                        border: Border.all(
                          color: brutal.ink,
                          width: settings.accentColorValue == color.toARGB32() ? 4 : 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Estilo brutalista',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SliderRow(
                  label: 'Grosor de borde',
                  value: settings.borderWidth,
                  min: 1,
                  max: 4,
                  divisions: 3,
                  display: settings.borderWidth.toStringAsFixed(0),
                  onChanged: notifier.setBorderWidth,
                ),
                _SliderRow(
                  label: 'Tamaño de sombra',
                  value: settings.shadowOffset,
                  min: 0,
                  max: 8,
                  divisions: 8,
                  display: settings.shadowOffset.toStringAsFixed(0),
                  onChanged: notifier.setShadowOffset,
                ),
                _SliderRow(
                  label: 'Radio',
                  value: settings.radius,
                  min: 0,
                  max: 12,
                  divisions: 12,
                  display: settings.radius.toStringAsFixed(0),
                  onChanged: notifier.setRadius,
                ),
                const SizedBox(height: 8),
                Text('Fuente', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final font in BrutalTokens.fontFamilies)
                      BrutalChip(
                        label: font,
                        selected: settings.fontFamily == font,
                        onTap: () => notifier.setFontFamily(font),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                BrutalButton(
                  onPressed: notifier.resetStyle,
                  color: brutal.surface,
                  child: const Text('Restablecer estilo'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Preferencias',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Vista por defecto', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    BrutalChip(label: 'Lista', selected: settings.defaultView == HomeViewMode.list, onTap: () => notifier.setDefaultView(HomeViewMode.list)),
                    BrutalChip(label: 'Cuadrícula', selected: settings.defaultView == HomeViewMode.grid, onTap: () => notifier.setDefaultView(HomeViewMode.grid)),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Orden por defecto', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    BrutalChip(label: 'Más recientes', selected: settings.defaultSort == SortMode.newest, onTap: () => notifier.setDefaultSort(SortMode.newest)),
                    BrutalChip(label: 'Más antiguos', selected: settings.defaultSort == SortMode.oldest, onTap: () => notifier.setDefaultSort(SortMode.oldest)),
                    BrutalChip(label: 'Título A-Z', selected: settings.defaultSort == SortMode.title, onTap: () => notifier.setDefaultSort(SortMode.title)),
                    BrutalChip(label: 'Por red', selected: settings.defaultSort == SortMode.network, onTap: () => notifier.setDefaultSort(SortMode.network)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Datos',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    BrutalButton(
                      onPressed: () => _export(context, ref),
                      child: const Text('Exportar backup'),
                    ),
                    BrutalButton(
                      onPressed: () => _import(context, ref),
                      color: brutal.surface,
                      child: const Text('Importar backup'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('La importación omite links cuya URL normalizada ya existe.', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Acerca de',
            child: Text('Save Links guarda tus links localmente en tu dispositivo.', style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BrutalBox(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.display,
    required this.onChanged,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
            Text(display, style: theme.textTheme.bodyMedium),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
