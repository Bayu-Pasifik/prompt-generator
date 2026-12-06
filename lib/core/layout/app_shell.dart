import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/generator/generator_controller.dart';
import '../../features/library/providers.dart';
import '../../features/result/providers.dart';
import '../../l10n/app_localizations.dart';
import '../router/app_router.dart';
import 'breakpoints.dart';
import 'shell_shortcuts.dart';

class _Dest {
  const _Dest(this.route, this.icon, this.selectedIcon);
  final String route;
  final IconData icon;
  final IconData selectedIcon;
}

const _dests = <_Dest>[
  _Dest(Routes.create, Icons.add_circle_outline, Icons.add_circle),
  _Dest(Routes.library, Icons.video_library_outlined, Icons.video_library),
  _Dest(Routes.memories, Icons.psychology_outlined, Icons.psychology),
  _Dest(Routes.search, Icons.search, Icons.search),
  _Dest(Routes.settings, Icons.settings_outlined, Icons.settings),
];

String _label(AppLocalizations l, String route) => switch (route) {
  Routes.create => l.navCreate,
  Routes.library => l.navLibrary,
  Routes.memories => l.navMemories,
  Routes.search => l.navSearch,
  Routes.settings => l.navSettings,
  _ => l.appName,
};

/// Halaman Hasil dan Mode Manual dianggap bagian dari grup "Buat".
String _group(String location) {
  if (location == Routes.result || location == Routes.manual) {
    return Routes.create;
  }
  return location;
}

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ShellShortcuts(location: location, child: _buildShell(context));

  Widget _buildShell(BuildContext context) {
    final l = AppLocalizations.of(context);
    final size = Breakpoints.ofContext(context);
    final group = _group(location);
    final selected = _dests.indexWhere((d) => d.route == group);

    switch (size) {
      case ScreenSize.expanded:
        return Scaffold(
          body: Row(
            children: [
              SizedBox(width: 240, child: _SidebarContent(location: group)),
              const VerticalDivider(width: 1),
              Expanded(child: child),
            ],
          ),
        );
      case ScreenSize.medium:
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: selected < 0 ? 0 : selected,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: (i) => context.go(_dests[i].route),
                destinations: [
                  for (final d in _dests)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(_label(l, d.route)),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: child),
            ],
          ),
        );
      case ScreenSize.compact:
        const bottom = [Routes.create, Routes.library, Routes.search];
        final bottomIndex = bottom.indexOf(group);
        return Scaffold(
          appBar: AppBar(title: Text(_label(l, group))),
          drawer: Drawer(
            child: SafeArea(
              child: _SidebarContent(location: group, inDrawer: true),
            ),
          ),
          body: child,
          bottomNavigationBar: NavigationBar(
            selectedIndex: bottomIndex < 0 ? 0 : bottomIndex,
            onDestinationSelected: (i) => context.go(bottom[i]),
            destinations: [
              for (final r in bottom)
                NavigationDestination(
                  icon: Icon(_dests.firstWhere((d) => d.route == r).icon),
                  selectedIcon: Icon(
                    _dests.firstWhere((d) => d.route == r).selectedIcon,
                  ),
                  label: _label(l, r),
                ),
            ],
          ),
        );
    }
  }
}

class _SidebarContent extends ConsumerWidget {
  const _SidebarContent({required this.location, this.inDrawer = false});

  final String location;
  final bool inDrawer;

  void _go(BuildContext context, String route) {
    if (inDrawer) Navigator.of(context).pop();
    context.go(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final recents = ref.watch(libraryProvider).take(6).toList();

    Widget item(_Dest d) {
      final sel = location == d.route;
      return ListTile(
        dense: true,
        selected: sel,
        selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(sel ? d.selectedIcon : d.icon, size: 20),
        title: Text(_label(l, d.route)),
        onTap: () => _go(context, d.route),
      );
    }

    return Material(
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.appName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                ref.read(generatorProvider).cancel(silent: true);
                ref.read(resultProvider.notifier).startBlank();
                _go(context, Routes.create);
              },
              icon: const Icon(Icons.add),
              label: Text(l.newPrompt),
            ),
            const SizedBox(height: 8),
            item(_dests[1]),
            item(_dests[2]),
            item(_dests[3]),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                l.recentLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView(
                children: [
                  for (final r in recents)
                    ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      title: Text(
                        r.title.isEmpty ? l.untitled : r.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        ref.read(resultProvider.notifier).open(r);
                        _go(context, Routes.result);
                      },
                    ),
                ],
              ),
            ),
            item(_dests[4]),
          ],
        ),
      ),
    );
  }
}
