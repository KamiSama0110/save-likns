import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:save_links/core/theme/brutal_theme.dart';
import 'package:save_links/features/shell/share_intent_listener.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final items = const [
      _NavItem(label: 'Inicio', icon: Icons.home),
      _NavItem(label: 'Colecciones', icon: Icons.folder),
      _NavItem(label: 'Buscar', icon: Icons.search),
      _NavItem(label: 'Ajustes', icon: Icons.settings),
    ];

    return ShareIntentListener(
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: brutal.boxDecoration(color: brutal.surface),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _BrutalNavButton(
                    item: items[i],
                    selected: navigationShell.currentIndex == i,
                    onTap: () => _onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.icon});
  final String label;
  final IconData icon;
}

class _BrutalNavButton extends StatelessWidget {
  const _BrutalNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brutal = BrutalTheme.of(context);
    final bg = selected ? brutal.accent : brutal.surface;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: bg,
          border: selected ? brutal.border : Border.all(color: Colors.transparent, width: brutal.borderWidth),
          borderRadius: brutal.borderRadius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: selected ? 1.05 : 1.0,
              duration: const Duration(milliseconds: 180),
              child: Icon(item.icon, size: 22, color: brutal.ink),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: brutal.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
