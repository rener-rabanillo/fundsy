import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/l10n/app_localizations.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/widgets/time_left.dart';

void main() {
  final now = DateTime(2026, 12, 10, 12);
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('uses the largest fitting unit, rounded down', () {
    final cases = {
      const Duration(seconds: 20): '1 minute left',
      const Duration(minutes: 1): '1 minute left',
      const Duration(minutes: 59): '59 minutes left',
      const Duration(hours: 1): '1 hour left',
      const Duration(hours: 23, minutes: 59): '23 hours left',
      const Duration(days: 1): '1 day left',
      const Duration(days: 14, hours: 23): '14 days left',
      const Duration(days: 15): '2 weeks left',
      const Duration(days: 21): '3 weeks left',
      const Duration(days: 29): '4 weeks left',
      const Duration(days: 30): '1 month left',
      const Duration(days: 60): '2 months left',
      const Duration(days: 364): '12 months left',
      const Duration(days: 365): '1 year left',
      const Duration(days: 800): '2 years left',
    };
    cases.forEach((left, expected) => expect(formatTimeLeft(l10n, now.add(left), now: now), expected, reason: '$left'));
  });

  test('Filipino', () {
    final fil = lookupAppLocalizations(const Locale('fil'));
    expect(formatTimeLeft(fil, now.add(const Duration(days: 3)), now: now), '3 araw na lang');
    expect(formatTimeLeft(fil, now, now: now), 'Takdang petsa na');
  });

  test('due or overdue', () {
    expect(formatTimeLeft(l10n, now, now: now), 'Due now');
    expect(formatTimeLeft(l10n, now.subtract(const Duration(hours: 2)), now: now), 'Due now');
    expect(formatTimeUntil(l10n, now, now: now), isNull);
  });
}
