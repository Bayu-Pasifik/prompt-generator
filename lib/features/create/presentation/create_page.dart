import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';
import '../../discover/domain/discover_item.dart';
import '../../discover/presentation/discover_section.dart';
import '../../generator/generator_controller.dart';
import '../../generator/quick_mode.dart';
import '../../memories/providers.dart';
import '../../result/providers.dart';
import '../../settings/presentation/readiness.dart';
import '../../settings/providers.dart';
import '../domain/prompt_type.dart';

/// Layar Buat: satu kolom ide, pemilih tipe, mode Prompt/Template, Discover.
class CreatePage extends ConsumerStatefulWidget {
  const CreatePage({super.key});

  @override
  ConsumerState<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends ConsumerState<CreatePage> {
  final _idea = TextEditingController();
  final _focus = FocusNode();
  PromptType _type = PromptType.auto;
  bool _template = false;
  bool _useMemories = true;
  int _hintIndex = 0;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    _hintTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _idea.text.isEmpty) {
        setState(() => _hintIndex = (_hintIndex + 1) % 3);
      }
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _idea.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _quick() {
    final idea = _idea.text.trim();
    if (idea.isEmpty) {
      _focus.requestFocus();
      return;
    }
    runQuickMode(
      ref,
      idea: idea,
      type: _type,
      asTemplate: _template,
      useMemories: _useMemories,
    );
    context.go(Routes.result);
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final idea = _idea.text.trim();
    if (idea.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.emptyIdea)));
      _focus.requestFocus();
      return;
    }
    if (!await ensureReadyToGenerate(context, ref, onQuick: _quick)) return;
    if (!mounted) return;
    final gen = ref.read(generatorProvider);
    gen.cancel(silent: true);
    unawaited(
      gen.generate(
        idea: idea,
        type: _type,
        asTemplate: _template,
        useMemories: _useMemories,
      ),
    );
    context.go(Routes.result);
  }

  void _pick(DiscoverItem item) {
    setState(() {
      _idea.text = item.idea;
      _idea.selection = TextSelection.collapsed(offset: item.idea.length);
      _type = item.type;
    });
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final compact = Breakpoints.ofContext(context) == ScreenSize.compact;
    final model = ref.watch(settingsProvider.select((s) => s.model));
    final memoryCount = ref.watch(activeMemoryTextsProvider).length;
    final hints = [
      l.createPlaceholder1,
      l.createPlaceholder2,
      l.createPlaceholder3,
    ];

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): _submit,
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.surface,
              theme.colorScheme.primary.withValues(alpha: 0.06),
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, compact ? 16 : 56, 16, 32),
              children: [
                Text(
                  l.createHeadline,
                  textAlign: TextAlign.center,
                  style:
                      (compact
                              ? theme.textTheme.headlineMedium
                              : theme.textTheme.displaySmall)
                          ?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Text(
                  l.createSub,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Column(
                      children: [
                        TextField(
                          controller: _idea,
                          focusNode: _focus,
                          minLines: 3,
                          maxLines: 10,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: hints[_hintIndex],
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _TypeMenu(
                                    value: _type,
                                    onChanged: (t) => setState(() => _type = t),
                                  ),
                                  if (memoryCount > 0)
                                    FilterChip(
                                      avatar: const Icon(
                                        Icons.psychology_outlined,
                                        size: 18,
                                      ),
                                      label: Text(
                                        '${l.useMemories} ($memoryCount)',
                                      ),
                                      selected: _useMemories,
                                      onSelected: (v) =>
                                          setState(() => _useMemories = v),
                                    ),
                                ],
                              ),
                            ),
                            if (!compact)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(
                                  model,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.55),
                                  ),
                                ),
                              ),
                            IconButton.filled(
                              tooltip: l.build,
                              onPressed: _idea.text.trim().isEmpty
                                  ? null
                                  : _submit,
                              icon: const Icon(Icons.arrow_upward),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: false,
                        icon: const Icon(Icons.description_outlined),
                        label: Text(l.modePrompt),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: const Icon(Icons.dashboard_customize_outlined),
                        label: Text(l.modeTemplate),
                      ),
                    ],
                    selected: {_template},
                    onSelectionChanged: (v) =>
                        setState(() => _template = v.first),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Tooltip(
                      message: l.quickModeHint,
                      child: TextButton.icon(
                        onPressed: _idea.text.trim().isEmpty ? null : _quick,
                        icon: const Icon(Icons.bolt),
                        label: Text(l.quickMode),
                      ),
                    ),
                    Tooltip(
                      message: l.manualModeHint,
                      child: TextButton.icon(
                        onPressed: () {
                          ref.read(generatorProvider).cancel(silent: true);
                          ref.read(resultProvider.notifier).startBlank();
                          context.go(Routes.manual);
                        },
                        icon: const Icon(Icons.edit_note),
                        label: Text(l.manualMode),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                DiscoverSection(onPick: _pick),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeMenu extends StatelessWidget {
  const _TypeMenu({required this.value, required this.onChanged});

  final PromptType value;
  final ValueChanged<PromptType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return PopupMenuButton<PromptType>(
      tooltip: l.promptTypeLabel,
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final t in PromptType.values)
          PopupMenuItem(
            value: t,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: t == value
                      ? Icon(
                          Icons.check,
                          size: 18,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                ),
                Text(
                  t.label(l),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    t.description(l),
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${l.promptTypeLabel}: ${value.label(l)}'),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
      ),
    );
  }
}
