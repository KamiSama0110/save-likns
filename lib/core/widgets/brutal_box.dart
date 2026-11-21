import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_theme.dart';

class BrutalBox extends StatelessWidget {
  const BrutalBox({
    super.key,
    required this.child,
    this.color,
    this.padding,
    this.margin,
    this.shadowOffset,
    this.width,
    this.height,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? shadowOffset;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final brutal = Theme.of(context).extension<BrutalTheme>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? BrutalTheme.dark()
            : BrutalTheme.light());
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: brutal.boxDecoration(
        color: color,
        shadowOffsetOverride: shadowOffset,
      ),
      child: child,
    );
  }
}
