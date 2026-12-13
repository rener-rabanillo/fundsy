import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/calendar/domain/entities/month_activity.dart';
import 'package:fundsy/features/calendar/domain/usecases/get_month_activity.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

/// The month shown on the calendar. Starts at the current month each time
/// the calendar opens.
class CalendarMonthController extends Notifier<YearMonth> {
  @override
  YearMonth build() => YearMonth.fromDateTime(DateTime.now());

  void previous() => state = state.previous;

  void next() => state = state.next;
}

final calendarMonthProvider = NotifierProvider.autoDispose<CalendarMonthController, YearMonth>(
  CalendarMonthController.new,
);

/// Each day's inflows and outflows in a month. Reloads by itself after local
/// writes (`reloadOnChanges`).
final monthActivityProvider = FutureProvider.autoDispose.family<MonthActivity, YearMonth>((ref, month) async {
  reloadOnChanges(ref, LocalTables.finance);
  final getMonthActivity = GetMonthActivity(await ref.watch(transactionRepositoryProvider.future));
  return getMonthActivity(month, currency: await ref.watch(currencyProvider.future));
});
