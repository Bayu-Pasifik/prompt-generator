import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../builder/domain/variable_parser.dart';
import '../export/export_service.dart';
import 'providers.dart';

const _export = ExportService();
const _vars = VariableParser();

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
}

/// Dialog isi variabel. null = dibatalkan; map kosong = salin apa adanya.
Future<Map<String, String>?> showVariablesDialog(
  BuildContext context,
  Set<String> names,
) {
  final l = AppLocalizations.of(context);
  final controllers = {for (final n in names) n: TextEditingController()};
  return showDialog<Map<String, String>>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.varsTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.varsBody),
              const SizedBox(height: 12),
              for (final n in names) ...[
                TextField(
                  controller: controllers[n],
                  decoration: InputDecoration(labelText: n),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(ctx, <String, String>{}),
          child: Text(l.varsSkip),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, {
            for (final e in controllers.entries) e.key: e.value.text,
          }),
          child: Text(l.varsCopy),
        ),
      ],
    ),
  ).whenComplete(() {
    for (final c in controllers.values) {
      c.dispose();
    }
  });
}

/// Teks final siap pakai; untuk template, meminta nilai variabel dulu.
Future<String?> _resolvedText(BuildContext context, WidgetRef ref) async {
  final text = ref.read(resultProvider.notifier).promptText;
  if (text.trim().isEmpty) return null;
  final record = ref.read(resultProvider).record;
  if (record != null && record.isTemplate) {
    final names = _vars.extractFromText(text);
    if (names.isNotEmpty) {
      final values = await showVariablesDialog(context, names);
      if (values == null) return null;
      return _vars.applyToText(text, values);
    }
  }
  return text;
}

Future<void> copyPrompt(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final text = await _resolvedText(context, ref);
  if (text == null) return;
  await _export.copy(text);
  await ref.read(resultProvider.notifier).flush();
  if (context.mounted) _toast(context, l.copied);
}

Future<void> exportPrompt(
  BuildContext context,
  WidgetRef ref,
  ExportFormat format,
) async {
  final l = AppLocalizations.of(context);
  final text = await _resolvedText(context, ref);
  if (text == null) return;
  final title = ref.read(resultProvider).record?.title ?? '';
  try {
    final path = await _export.saveFile(text, title: title, format: format);
    await ref.read(resultProvider.notifier).flush();
    if (path != null && context.mounted) _toast(context, l.exported(path));
  } catch (_) {
    if (context.mounted) _toast(context, l.exportFailed);
  }
}

Future<void> sharePrompt(BuildContext context, WidgetRef ref) async {
  final text = await _resolvedText(context, ref);
  if (text == null) return;
  final title = ref.read(resultProvider).record?.title;
  await _export.share(text, title: title);
  await ref.read(resultProvider.notifier).flush();
}

bool get canShare => Platform.isAndroid || Platform.isIOS;
