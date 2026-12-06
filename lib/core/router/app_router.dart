import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/create/presentation/create_page.dart';
import '../../features/discover/presentation/search_page.dart';
import '../../features/library/presentation/library_page.dart';
import '../../features/memories/presentation/memories_page.dart';
import '../../features/result/presentation/result_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../layout/app_shell.dart';

abstract class Routes {
  static const create = '/';
  static const result = '/result';
  static const manual = '/manual';
  static const library = '/library';
  static const memories = '/memories';
  static const search = '/search';
  static const settings = '/settings';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.create,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.create,
            pageBuilder: (c, s) => _page(s, const CreatePage()),
          ),
          GoRoute(
            path: Routes.result,
            pageBuilder: (c, s) => _page(s, const ResultPage()),
          ),
          GoRoute(
            path: Routes.manual,
            pageBuilder: (c, s) => _page(s, const ResultPage(manual: true)),
          ),
          GoRoute(
            path: Routes.library,
            pageBuilder: (c, s) => _page(s, const LibraryPage()),
          ),
          GoRoute(
            path: Routes.memories,
            pageBuilder: (c, s) => _page(s, const MemoriesPage()),
          ),
          GoRoute(
            path: Routes.search,
            pageBuilder: (c, s) => _page(s, const SearchPage()),
          ),
          GoRoute(
            path: Routes.settings,
            pageBuilder: (c, s) => _page(s, const SettingsPage()),
          ),
        ],
      ),
    ],
  );
});

Page<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);
