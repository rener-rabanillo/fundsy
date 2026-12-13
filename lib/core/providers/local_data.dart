import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/database/observed_database.dart';
import 'package:fundsy/core/providers/core_providers.dart';

/// Groups of SQLite tables that read providers depend on.
abstract final class LocalTables {
  /// The user's financial records. Balances, the money bag, budgets, reports
  /// and search all come from views joining several of them, so a provider
  /// that shows any of this data reloads when any of them changes.
  static const Set<String> finance = {
    'accounts',
    'cash_accounts',
    'credit_accounts',
    'liability_accounts',
    'loan_accounts',
    'categories',
    'transactions',
    'transfers',
    'monthly_budget_allocations',
    'goals',
    'scheduled_transactions',
  };

  static const Set<String> notifications = {'notifications'};
  static const Set<String> profile = {'profile'};
  static const Set<String> reminders = {'reminders'};
}

/// Makes the calling provider read the local database again whenever a
/// committed write changes one of [tables] (create, edit or delete, from a
/// screen, the automation or a sync). Call it first in the provider's body.
///
/// The provider keeps its current value while it reloads (Riverpod's
/// refresh), so screens don't flash a spinner. Bookkeeping tables
/// (`sync_outbox`, `sync_state`, `scheduled_notifications`) are in no group,
/// so uploads and reminder scheduling don't reload screens.
void reloadOnChanges(Ref ref, Set<String> tables) {
  final subscription = ref.watch(appDatabaseProvider).changes.listen((changed) {
    if (changed.contains(allTables) || changed.any(tables.contains)) ref.invalidateSelf();
  });
  ref.onDispose(subscription.cancel);
}
