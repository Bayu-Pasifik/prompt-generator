import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';
import '../../generator/generator_controller.dart';
import '../../settings/presentation/readiness.dart';
import '../providers.dart';

/// Banner status generate: streaming (dengan tombol hentikan), error
/// (coba lagi / Mode Manual), dan catatan teks mentah.
class GenerationPanel extends ConsumerWidget {
  const GenerationPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(resultProvider);
    final gen = ref.read(generatorProvider);

    Widget box({required Color color, required Widget child}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: child,
      ),
    );

    if (state.status == GenStatus.streaming) {
      return Semantics(
        liveRegion: true,
        label: l.generating,
        child: box(
          color: theme.colorScheme.primary,
          child: Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(l.generating)),
              TextButton.icon(
                onPressed: gen.cancel,
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(l.stopGenerating),
              ),
            ],
          ),
        ),
      );
    }

    if (state.status == GenStatus.error && state.error != null) {
      return box(
        color: theme.colorScheme.error,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Expanded(child: Text(state.error!.message(l))),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (state.error == GenErrorKind.key)
                  FilledButton(
                    onPressed: () => context.go(Routes.settings),
                    child: Text(l.openSettings),
                  )
                else
                  FilledButton(
                    onPressed: () async {
                      if (await ensureReadyToGenerate(context, ref)) {
                        await gen.retry();
                      }
                    },
                    child: Text(l.retry),
                  ),
                OutlinedButton(
                  onPressed: () {
                    final idea = state.record?.idea ?? '';
                    ref.read(resultProvider.notifier).startBlank(idea: idea);
                    context.go(Routes.manual);
                  },
                  child: Text(l.useManual),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (state.rawFallback) {
      return box(
        color: theme.colorScheme.tertiary,
        child: Row(
          children: [
            Icon(Icons.info_outline, color: theme.colorScheme.tertiary),
            const SizedBox(width: 8),
            Expanded(child: Text(l.rawFallbackNote)),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// Kotak "Perhalus": instruksi lanjutan untuk merevisi prompt.
class RefineBar extends ConsumerStatefulWidget {
  const RefineBar({super.key});

  @override
  ConsumerState<RefineBar> createState() => _RefineBarState();
}

class _RefineBarState extends ConsumerState<RefineBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    if (!await ensureReadyToGenerate(context, ref)) return;
    _controller.clear();
    await ref.read(generatorProvider).refine(text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(resultProvider);
    final busy = state.status == GenStatus.streaming;
    final hasContent = !state.sections.isEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !busy && hasContent,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: l.refineHint,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: l.build,
                  onPressed: busy || !hasContent ? null : () => _send(),
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (label, prompt) in [
                  (l.refineShorter, l.refineShorterPrompt),
                  (l.refineExample, l.refineExamplePrompt),
                  (l.refineFormal, l.refineFormalPrompt),
                ])
                  ActionChip(
                    label: Text(label),
                    onPressed: busy || !hasContent ? null : () => _send(prompt),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
