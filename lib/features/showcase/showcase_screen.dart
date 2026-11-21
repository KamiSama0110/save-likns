import 'package:flutter/material.dart';

import 'package:save_links/core/theme/app_theme.dart';
import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/core/theme/brutal_tokens.dart';
import 'package:save_links/core/widgets/brutal_app_bar.dart';
import 'package:save_links/core/widgets/brutal_bottom_sheet.dart';
import 'package:save_links/core/widgets/brutal_box.dart';
import 'package:save_links/core/widgets/brutal_button.dart';
import 'package:save_links/core/widgets/brutal_card.dart';
import 'package:save_links/core/widgets/brutal_chip.dart';
import 'package:save_links/core/widgets/brutal_switch.dart';
import 'package:save_links/core/widgets/brutal_text_field.dart';

class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  Color _accent = BrutalTokens.defaultAccent;
  double _borderWidth = BrutalTokens.defaultBorderWidth;
  double _shadowOffset = BrutalTokens.defaultShadowOffset;
  double _radius = BrutalTokens.defaultRadius;
  String _fontFamily = BrutalTokens.defaultFontFamily;
  bool _dark = false;
  bool _switchValue = true;
  String _selectedChip = 'Todos';

  BrutalTheme get _brutal => _dark
      ? BrutalTheme.dark(
          accent: _accent,
          borderWidth: _borderWidth,
          shadowOffset: _shadowOffset,
          radius: _radius,
          fontFamily: _fontFamily,
        )
      : BrutalTheme.light(
          accent: _accent,
          borderWidth: _borderWidth,
          shadowOffset: _shadowOffset,
          radius: _radius,
          fontFamily: _fontFamily,
        );

  @override
  Widget build(BuildContext context) {
    final brutal = _brutal;
    return Theme(
      data: _dark ? AppTheme.dark(brutal) : AppTheme.light(brutal),
      child: Builder(
        builder: (context) {
          final t = BrutalTheme.of(context);
          return Scaffold(
            appBar: const BrutalAppBar(title: 'Showcase brutalista'),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Text(
                  'Cambia los tokens y verás que todo se actualiza.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                _sectionTitle(context, 'Controles de tema'),
                BrutalBox(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label(context, 'Color de acento'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in BrutalTokens.palette)
                            GestureDetector(
                              onTap: () => setState(() => _accent = c),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: c,
                                  border: Border.all(
                                    color: t.ink,
                                    width: _accent == c ? 4 : 2,
                                  ),
                                  borderRadius: BorderRadius.circular(t.radius),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _sliderRow(
                        context,
                        'Grosor de borde',
                        _borderWidth,
                        1,
                        4,
                        (v) => setState(() => _borderWidth = v),
                      ),
                      _sliderRow(
                        context,
                        'Tamaño de sombra',
                        _shadowOffset,
                        0,
                        8,
                        (v) => setState(() => _shadowOffset = v),
                      ),
                      _sliderRow(
                        context,
                        'Radio',
                        _radius,
                        0,
                        12,
                        (v) => setState(() => _radius = v),
                      ),
                      const SizedBox(height: 8),
                      _label(context, 'Fuente'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final f in BrutalTokens.fontFamilies)
                            BrutalChip(
                              label: f,
                              selected: _fontFamily == f,
                              onTap: () => setState(() => _fontFamily = f),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Modo oscuro',
                              style: Theme.of(context).textTheme.bodyMedium),
                          BrutalSwitch(
                            value: _dark,
                            onChanged: (v) => setState(() => _dark = v),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sectionTitle(context, 'Botones'),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    BrutalButton(
                      onPressed: () {},
                      child: const Text('Guardar'),
                    ),
                    BrutalButton(
                      onPressed: () {},
                      color: BrutalTokens.pink,
                      child: const Text('Secundario'),
                    ),
                    BrutalButton(
                      onPressed: null,
                      child: const Text('Deshabilitado'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _sectionTitle(context, 'Chips'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final label in const ['Todos', 'Instagram', 'TikTok'])
                      BrutalChip(
                        label: label,
                        selected: _selectedChip == label,
                        onTap: () => setState(() => _selectedChip = label),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _sectionTitle(context, 'Campo de texto'),
                const BrutalTextField(
                  label: 'Pega un link',
                  hint: 'https://...',
                ),
                const SizedBox(height: 20),
                _sectionTitle(context, 'Tarjeta de link'),
                const BrutalCard(
                  title: 'Un video increíble que quiero guardar',
                  url: 'https://instagram.com/p/abc123',
                  networkLabel: 'instagram',
                  networkColor: Color(0xFFFF6B9D),
                  folderLabel: 'Favoritos',
                  dateLabel: '21 nov 2026',
                ),
                const SizedBox(height: 20),
                _sectionTitle(context, 'Switch y BottomSheet'),
                Row(
                  children: [
                    BrutalSwitch(
                      value: _switchValue,
                      onChanged: (v) => setState(() => _switchValue = v),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _switchValue ? 'Activo' : 'Inactivo',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BrutalButton(
                  onPressed: () => _openSheet(context),
                  child: const Text('Abrir bottom sheet'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
    );
  }

  Widget _label(BuildContext context, String text) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }

  Widget _sliderRow(
    BuildContext context,
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.bodyMedium),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).round(),
          activeColor: BrutalTheme.of(context).accent,
          inactiveColor: BrutalTheme.of(context).ink.withValues(alpha: 0.2),
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _openSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => BrutalBottomSheet(
        title: 'Guardado rápido',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrutalTextField(label: 'Link', hint: 'https://...'),
            const SizedBox(height: 12),
            BrutalButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      ),
    );
  }
}
