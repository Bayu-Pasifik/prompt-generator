import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';
import '../../builder/domain/prompt_sections.dart';
import '../../builder/presentation/section_card.dart';
import '../providers.dart';
import '../result_actions.dart';
import 'generation_panel.dart';
import 'preview_panel.dart';

/// Halaman Hasil (setelah generate) dan Mode Manual (isi sendiri).
class ResultPage extends ConsumerStatefulWidget {
  const ResultPage({super.key, this.manual = false});

  final bool manual;

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      if (ref.read(resultProvider).record == null) {
        ref.read(resultProvider.notifier).startBlank();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final record = ref.watch(resultProvider.select((s) => s.record));
    if (record == null) return const SizedBox.shrink();

    final size = Breakpoints.ofContext(context);
    final cards = _CardsColumn(manual: widget.manual);

    if (size == ScreenSize.expanded) {
      return Column(
        children: [
          _Header(manual: widget.manual),
          const Divider(height: 1),
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 11, child: cards),
                const VerticalDivider(width: 1),
                const Expanded(flex: 9, child: PreviewPanel()),
              ],
            ),
          ),
        ],
      );
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          _Header(manual: widget.manual),
          TabBar(
            tabs: [
              Tab(text: l.tabCards),
              Tab(text: l.tabPreview),
            ],
          ),
          Expanded(
            child: Stack(
              children: [
                TabBarView(
                  children: [cards, const PreviewPanel(showActions: false)],
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Consumer(
                    builder: (context, ref, _) {
                      final empty = ref
                          .watch(promptTextProvider)
                          .trim()
                          .isEmpty;
                      return FloatingActionButton.extended(
                        onPressed: empty
                            ? null
                            : () => copyPrompt(context, ref),
                        icon: const Icon(Icons.copy),
                        label: Text(l.copyPrompt),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerStatefulWidget {
  const _Header({required this.manual});

  final bool manual;

  @override
  ConsumerState<_Header> createState() => _HeaderState();
}

class _HeaderState extends ConsumerState<_Header> {
  late final TextEditingController _title;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(
      text: ref.read(resultProvider).record?.title ?? '',
    );
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(resultProvider);
    final record = state.record!;

    // Sinkronkan judul bila berubah dari luar (otomatis / buka record lain).
    if (record.title != _title.text) {
      _title.value = TextEditingValue(
        text: record.title,
        selection: TextSelection.collapsed(offset: record.title.length),
      );
    }

    final ctrl = ref.read(resultProvider.notifier);
    final filled = state.sections.filledCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _title,
                  onChanged: ctrl.setTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.manual ? l.manualMode : l.untitled,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (!widget.manual)
                      Text(
                        record.type.label(l),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    Text(
                      l.filledOf(filled, SectionKey.values.length),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.undo,
            onPressed: state.canUndo ? ctrl.undo : null,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: l.redo,
            onPressed: state.canRedo ? ctrl.redo : null,
            icon: const Icon(Icons.redo),
          ),
          IconButton(
            tooltip: l.favorite,
            onPressed: ctrl.toggleFavorite,
            icon: Icon(
              record.isFavorite ? Icons.star : Icons.star_border,
              color: record.isFavorite ? theme.colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardsColumn extends ConsumerWidget {
  const _CardsColumn({required this.manual});

  final bool manual;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(resultProvider);
    final ctrl = ref.read(resultProvider.notifier);
    final streaming = state.status == GenStatus.streaming;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        if (!manual) const GenerationPanel(),
        for (final key in SectionKey.values) ...[
          SectionCard(
            sectionKey: key,
            value: state.sections.get(key),
            streaming: streaming,
            onChanged: (v) => ctrl.editSection(key, v),
          ),
          const SizedBox(height: 12),
        ],
        if (!manual) const RefineBar(),
      ],
    );
  }
}
