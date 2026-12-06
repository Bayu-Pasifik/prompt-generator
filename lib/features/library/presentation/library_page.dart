import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/time_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';
import '../../result/providers.dart';
import '../domain/prompt_record.dart';
import '../providers.dart';

enum _Tab { all, favorites, templates }

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _search = TextEditingController();
  _Tab _tab = _Tab.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<PromptRecord> _filter(List<PromptRecord> all) {
    final q = _search.text.trim().toLowerCase();
    return all.where((r) {
      final okTab = switch (_tab) {
        _Tab.all => true,
        _Tab.favorites => r.isFavorite,
        _Tab.templates => r.isTemplate,
      };
      return okTab && (q.isEmpty || r.searchText.contains(q));
    }).toList();
  }

  void _open(PromptRecord r) {
    ref.read(resultProvider.notifier).open(r);
    context.go(Routes.result);
  }

  Future<void> _delete(PromptRecord r) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final lib = ref.read(libraryProvider.notifier);
    await lib.remove(r.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.deleted),
          action: SnackBarAction(label: l.undo, onPressed: () => lib.upsert(r)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = ref.watch(libraryProvider);
    final items = _filter(all);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final t in _Tab.values)
                    ChoiceChip(
                      label: Text(switch (t) {
                        _Tab.all => l.tabAll,
                        _Tab.favorites => l.tabFavorites,
                        _Tab.templates => l.tabTemplates,
                      }),
                      selected: _tab == t,
                      onSelected: (_) => setState(() => _tab = t),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 48,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              all.isEmpty ? l.libraryEmpty : l.noResults,
                              textAlign: TextAlign.center,
                            ),
                            if (all.isEmpty) ...[
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => context.go(Routes.create),
                                child: Text(l.newPrompt),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final r = items[i];
                        return Dismissible(
                          key: ValueKey(r.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.delete,
                              color: theme.colorScheme.onError,
                            ),
                          ),
                          onDismissed: (_) => _delete(r),
                          child: _RecordTile(
                            record: r,
                            onOpen: () => _open(r),
                            onDelete: () => _delete(r),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordTile extends ConsumerWidget {
  const _RecordTile({
    required this.record,
    required this.onOpen,
    required this.onDelete,
  });

  final PromptRecord record;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lib = ref.read(libraryProvider.notifier);
    final snippet = record.sections.task.trim().isNotEmpty
        ? record.sections.task.trim()
        : record.idea.trim();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title.isEmpty ? l.untitled : record.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (snippet.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Chip(record.type.label(l)),
                        if (record.isTemplate) _Chip(l.modeTemplate),
                        Text(
                          relativeTime(l, record.updatedAt),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.favorite,
                onPressed: () => lib.toggleFavorite(record.id),
                icon: Icon(
                  record.isFavorite ? Icons.star : Icons.star_border,
                  color: record.isFavorite ? theme.colorScheme.primary : null,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  switch (v) {
                    case 'open':
                      onOpen();
                    case 'dup':
                      await lib.duplicate(record.id);
                    case 'tpl':
                      await lib.saveAsTemplate(record.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l.templateSaved)),
                        );
                      }
                    case 'del':
                      onDelete();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'open', child: Text(l.open)),
                  PopupMenuItem(value: 'dup', child: Text(l.duplicate)),
                  PopupMenuItem(value: 'tpl', child: Text(l.saveAsTemplate)),
                  PopupMenuItem(value: 'del', child: Text(l.delete)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
