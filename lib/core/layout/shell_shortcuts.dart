import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/export/export_service.dart';
import '../../features/generator/generator_controller.dart';
import '../../features/result/providers.dart';
import '../../features/result/result_actions.dart';
import '../router/app_router.dart';

/// Shortcut keyboard global (utamanya Windows):
/// Ctrl+N prompt baru, Ctrl+K / Ctrl+F cari, Ctrl+S simpan, Ctrl+E ekspor .md,
/// Ctrl+Enter salin (di Hasil), Ctrl+Z / Ctrl+Y urungkan/ulangi revisi
/// (hanya bila fokus tidak di kolom teks), Esc hentikan generate.
class ShellShortcuts extends ConsumerWidget {
  const ShellShortcuts({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  bool get _onResult => location == Routes.result || location == Routes.manual;

  bool _editingText() {
    final ctx = FocusManager.instance.primaryFocus?.context;
    return ctx?.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.read(resultProvider.notifier);
    final gen = ref.read(generatorProvider);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () {
          gen.cancel(silent: true);
          result.startBlank();
          context.go(Routes.create);
        },
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            context.go(Routes.search),
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            context.go(Routes.search),
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (gen.busy) gen.cancel();
        },
        if (_onResult) ...{
          const SingleActivator(LogicalKeyboardKey.keyS, control: true): () =>
              result.flush(),
          const SingleActivator(LogicalKeyboardKey.keyE, control: true): () =>
              exportPrompt(context, ref, ExportFormat.md),
          const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
              copyPrompt(context, ref),
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () {
            if (!_editingText()) result.undo();
          },
          const SingleActivator(LogicalKeyboardKey.keyY, control: true): () {
            if (!_editingText()) result.redo();
          },
        },
      },
      child: Focus(autofocus: true, skipTraversal: true, child: child),
    );
  }
}
