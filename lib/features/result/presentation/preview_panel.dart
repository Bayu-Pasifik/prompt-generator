import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../export/export_service.dart';
import '../providers.dart';
import '../result_actions.dart';

/// Pratinjau prompt final (Markdown) beserta aksi salin/ekspor.
class PreviewPanel extends ConsumerWidget {
  const PreviewPanel({super.key, this.showActions = true});

  final bool showActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = ref.watch(promptTextProvider);
    final empty = text.trim().isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Text(
                l.previewTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                l.characters(text.length),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor),
            ),
            child: empty
                ? Center(
                    child: Text(
                      l.emptyPromptHint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: SelectableText(text, style: monoStyle(context)),
                  ),
          ),
        ),
        if (showActions)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: empty ? null : () => copyPrompt(context, ref),
                  icon: const Icon(Icons.copy),
                  label: Text(l.copyPrompt),
                ),
                OutlinedButton.icon(
                  onPressed: empty
                      ? null
                      : () => exportPrompt(context, ref, ExportFormat.md),
                  icon: const Icon(Icons.description_outlined),
                  label: Text(l.exportMd),
                ),
                OutlinedButton.icon(
                  onPressed: empty
                      ? null
                      : () => exportPrompt(context, ref, ExportFormat.txt),
                  icon: const Icon(Icons.text_snippet_outlined),
                  label: Text(l.exportTxt),
                ),
                if (canShare)
                  OutlinedButton.icon(
                    onPressed: empty ? null : () => sharePrompt(context, ref),
                    icon: const Icon(Icons.share),
                    label: Text(l.share),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
