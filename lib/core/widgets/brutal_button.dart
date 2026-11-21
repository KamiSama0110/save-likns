import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_theme.dart';

class BrutalButton extends StatefulWidget {
  const BrutalButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.expand = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final bool expand;

  @override
  State<BrutalButton> createState() => _BrutalButtonState();
}

class _BrutalButtonState extends State<BrutalButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final brutal = Theme.of(context).extension<BrutalTheme>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? BrutalTheme.dark()
            : BrutalTheme.light());
    final offset = _pressed ? 0.0 : brutal.shadowOffset;
    final translate = _pressed ? brutal.shadowOffset : 0.0;
    final enabled = widget.onPressed != null;
    final bg = widget.color ?? brutal.accent;

    Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(translate, translate, 0),
      padding: widget.padding,
      decoration: brutal.boxDecoration(
        color: enabled ? bg : bg.withValues(alpha: 0.5),
        shadowOffsetOverride: offset,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: brutal.ink,
          fontFamily: 'Space Grotesk',
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: brutal.ink),
          child: widget.child,
        ),
      ),
    );

    if (widget.expand) {
      content = SizedBox(width: double.infinity, child: Center(child: content));
    }

    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled
            ? (_) {
                _setPressed(false);
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: content,
      ),
    );
  }
}
