import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/discover_item.dart';
import '../providers.dart';

/// Galeri prompt siap pakai, difilter per peran dan pencarian.
class DiscoverSection extends ConsumerStatefulWidget {
  const DiscoverSection({super.key, required this.onPick});

  final ValueChanged<DiscoverItem> onPick;

  @override
  ConsumerState<DiscoverSection> createState() => _DiscoverSectionState();
}

class _DiscoverSectionState extends ConsumerState<DiscoverSection> {
  String? _role;
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final catalog = ref.watch(discoverCatalogProvider).value;
    if (catalog == null || catalog.items.isEmpty) {
      return const SizedBox.shrink();
    }

    final q = _query.text.trim().toLowerCase();
    final items = catalog.items.where((i) {
      final okRole = _role == null || i.roles.contains(_role);
      return okRole && (q.isEmpty || i.searchText.contains(q));
    }).toList();
    final compact = Breakpoints.ofContext(context) == ScreenSize.compact;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.discoverTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l.discoverSub,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _query,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l.searchHint,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l.discoverAll),
                selected: _role == null,
                onSelected: (_) => setState(() => _role = null),
              ),
              for (final r in catalog.roles) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(r.label),
                  selected: _role == r.id,
                  onSelected: (_) => setState(() => _role = r.id),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(l.noResults)),
          ),
        for (final category in catalog.categoriesFor(items)) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            child: Text(
              category,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in items.where((i) => i.category == category))
                SizedBox(
                  width: compact ? double.infinity : 250,
                  child: DiscoverCard(
                    item: item,
                    onTap: () => widget.onPick(item),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class DiscoverCard extends StatelessWidget {
  const DiscoverCard({super.key, required this.item, required this.onTap});

  final DiscoverItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
