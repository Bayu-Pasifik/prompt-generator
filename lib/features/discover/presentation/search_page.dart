import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/providers.dart';
import '../../memories/providers.dart';
import '../../result/providers.dart';
import '../providers.dart';

/// Pencarian global: Library, Discover, Memories.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final q = _q.text.trim().toLowerCase();

    final prompts = q.isEmpty
        ? const []
        : ref
              .watch(libraryProvider)
              .where((r) => r.searchText.contains(q))
              .toList();
    final memories = q.isEmpty
        ? const []
        : ref
              .watch(memoriesProvider)
              .where((m) => m.text.toLowerCase().contains(q))
              .toList();
    final discover = q.isEmpty
        ? const []
        : (ref.watch(discoverCatalogProvider).value?.items ?? const [])
              .where((i) => i.searchText.contains(q))
              .toList();
    final nothing = prompts.isEmpty && memories.isEmpty && discover.isEmpty;

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                controller: _q,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: q.isEmpty
                  ? const SizedBox.shrink()
                  : nothing
                  ? Center(child: Text(l.noResults))
                  : ListView(
                      children: [
                        if (prompts.isNotEmpty) header(l.searchGroupLibrary),
                        for (final r in prompts)
                          ListTile(
                            title: Text(r.title.isEmpty ? l.untitled : r.title),
                            subtitle: Text(
                              r.sections.task.isNotEmpty
                                  ? r.sections.task
                                  : r.idea,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              ref.read(resultProvider.notifier).open(r);
                              context.go(Routes.result);
                            },
                          ),
                        if (discover.isNotEmpty) header(l.searchGroupDiscover),
                        for (final i in discover)
                          ListTile(
                            title: Text(i.title),
                            subtitle: Text(i.description),
                            onTap: () => context.go(Routes.create),
                          ),
                        if (memories.isNotEmpty) header(l.searchGroupMemories),
                        for (final m in memories)
                          ListTile(
                            title: Text(
                              m.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => context.go(Routes.memories),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
