import 'package:fundsy/l10n/app_localizations.dart';

/// How long until [dueAt] in one rounded-down unit: "2 months", "3 weeks",
/// "14 days", "1 day", "1 hour", "1 minute". Days are used up to 14, weeks
/// under 30 days, then months (30 days each) and years. Null when it's due.
String? formatTimeUntil(AppLocalizations l10n, DateTime dueAt, {required DateTime now}) {
  final left = dueAt.difference(now);
  if (left.inSeconds <= 0) return null;

  final days = left.inDays;
  if (left.inMinutes < 60) return l10n.timeMinutes(left.inMinutes < 1 ? 1 : left.inMinutes);
  if (left.inHours < 24) return l10n.timeHours(left.inHours);
  if (days <= 14) return l10n.timeDays(days);
  if (days < 30) return l10n.timeWeeks(days ~/ 7);
  if (days < 365) return l10n.timeMonths(days ~/ 30);
  return l10n.timeYears(days ~/ 365);
}

/// The upcoming cards' remaining time: "2 months left" … "1 minute left", or
/// "Due now".
String formatTimeLeft(AppLocalizations l10n, DateTime dueAt, {required DateTime now}) {
  final until = formatTimeUntil(l10n, dueAt, now: now);
  return until == null ? l10n.dueNow : l10n.timeLeft(until);
}
