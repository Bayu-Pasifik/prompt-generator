import '../../l10n/app_localizations.dart';

String relativeTime(AppLocalizations l, DateTime t, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(t);
  if (diff.inMinutes < 1) return l.timeNow;
  if (diff.inMinutes < 60) return l.timeMinutes(diff.inMinutes);
  if (diff.inHours < 24) return l.timeHours(diff.inHours);
  if (diff.inDays < 7) return l.timeDays(diff.inDays);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year}';
}
