import 'package:flutter/material.dart';

import 'package:save_links/core/theme/brutal_theme.dart';

class BrutalSwitch extends StatelessWidget {
  const BrutalSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 64,
        height: 36,
        padding: const EdgeInsets.all(3),
        decoration: brutal.boxDecoration(
          color: value ? brutal.accent : brutal.surface,
          shadowOffsetOverride: 2,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 120),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: brutal.surface,
              border: brutal.border,
              borderRadius: BorderRadius.circular(
                brutal.radius > 4 ? 4 : brutal.radius,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
