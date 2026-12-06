import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../result/providers.dart';
import '../providers.dart';

/// Memastikan API key ada dan pemberitahuan privasi sudah disetujui sebelum
/// memanggil LLM. Mengembalikan true bila boleh lanjut.
Future<bool> ensureReadyToGenerate(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onQuick,
}) async {
  final l = AppLocalizations.of(context);

  final hasKey = await ref.read(apiKeyProvider.future);
  if (!context.mounted) return false;
  if (!hasKey) {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.needKeyTitle),
        content: Text(l.needKeyBody),
        actions: [
          if (onQuick != null)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'quick'),
              child: Text(l.useQuick),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'manual'),
            child: Text(l.useManual),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'settings'),
            child: Text(l.openSettings),
          ),
        ],
      ),
    );
    if (!context.mounted) return false;
    if (choice == 'quick') {
      onQuick?.call();
    } else if (choice == 'manual') {
      ref.read(resultProvider.notifier).startBlank();
      context.go(Routes.manual);
    } else if (choice == 'settings') {
      context.go(Routes.settings);
    }
    return false;
  }

  if (!ref.read(settingsProvider).privacyAccepted) {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.privacyNoticeTitle),
        content: Text(l.privacyNotice),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.privacyContinue),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    await ref
        .read(settingsProvider.notifier)
        .update((s) => s.copyWith(privacyAccepted: true));
  }
  return true;
}
