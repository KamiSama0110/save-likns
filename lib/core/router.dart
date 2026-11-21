import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:save_links/features/folders/folder_links_screen.dart';
import 'package:save_links/features/folders/folders_screen.dart';
import 'package:save_links/features/home/home_screen.dart';
import 'package:save_links/features/link_detail/link_detail_screen.dart';
import 'package:save_links/features/search/search_screen.dart';
import 'package:save_links/features/settings/settings_screen.dart';
import 'package:save_links/features/shell/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: HomeScreen()),
              routes: [
                GoRoute(
                  path: 'link/:id',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return LinkDetailScreen(linkId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/folders',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: FoldersScreen()),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return FolderLinksScreen(folderId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: SearchScreen()),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: SettingsScreen()),
            ),
          ],
        ),
      ],
    ),
  ],
);
