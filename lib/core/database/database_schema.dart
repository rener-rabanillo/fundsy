/// The complete SQLite schema for Fundsy.
///
/// Conventions (see `.claude/rules/database.md`):
/// - Entity ids are UUID v7 stored as 16-byte BLOBs.
/// - Amounts are INTEGER minor units. The currency is an app setting and is
///   never stored here.
/// - From the user's point of view a `debit` is money leaving an account and a
///   `credit` is money entering it. For every account type,
///   `balance = SUM(credit) - SUM(debit)`, so credit, liability and loan
///   balances are negative while money is owed.
/// - Calendar values the user picks (transaction dates, due dates, schedule
///   dates) are stored as local wall-clock text: `YYYY-MM-DD` or
///   `YYYY-MM-DDTHH:MM:SS`. Audit timestamps (`created_at`, `updated_at`) are
///   UTC ISO-8601 with a trailing `Z`.
abstract final class DatabaseSchema {
  /// Every statement needed to create a fresh database, in dependency order.
  static const List<String> statements = [...tables, ...indexes, ...views, ...triggers];

  static const List<String> tables = [
    _categories,
    _accounts,
    _cashAccounts,
    _creditAccounts,
    _liabilityAccounts,
    _loanAccounts,
    _monthlyBudgetAllocations,
    _goals,
    _scheduledTransactions,
    _transactions,
    _transfers,
    _reminders,
    _scheduledNotifications,
    _notifications,
    _profile,
    _syncOutbox,
    _syncState,
  ];

  static const String _utcNow = "(strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))";
  static const String _dateGlob = "'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'";
  static const String _localDateTimeGlob =
      "'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]T[0-2][0-9]:[0-5][0-9]:[0-5][0-9]'";
  static const String _monthGlob = "'[0-9][0-9][0-9][0-9]-[0-1][0-9]'";

  // ---------------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------------

  static const String _categories =
      '''
    CREATE TABLE IF NOT EXISTS categories (
      id BLOB PRIMARY KEY,
      type TEXT NOT NULL,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      color INTEGER NOT NULL,
      is_hidden INTEGER NOT NULL DEFAULT 0,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      UNIQUE (id, type),
      CONSTRAINT check_categories_id CHECK (length(id) = 16),
      CONSTRAINT check_categories_type CHECK (type IN ('income', 'expense')),
      CONSTRAINT check_categories_name CHECK (length(trim(name)) > 0),
      CONSTRAINT check_categories_is_hidden CHECK (is_hidden IN (0, 1)),
      CONSTRAINT check_categories_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  // ---------------------------------------------------------------------------
  // Accounts (supertype + one subtype table per detail shape)
  //
  // On-budget accounts: cash. Off-budget: asset (a cash account left out of
  // the budget), credit, liability, loan.
  // The balance is never stored; read it from the `all_accounts` view.
  // ---------------------------------------------------------------------------

  static const String _accounts =
      '''
    CREATE TABLE IF NOT EXISTS accounts (
      id BLOB PRIMARY KEY,
      type TEXT NOT NULL,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      color INTEGER NOT NULL,
      is_closed INTEGER NOT NULL DEFAULT 0,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      UNIQUE (id, type),
      CONSTRAINT check_accounts_id CHECK (length(id) = 16),
      CONSTRAINT check_accounts_type CHECK (type IN ('cash', 'credit', 'asset', 'liability', 'loan')),
      CONSTRAINT check_accounts_name CHECK (length(trim(name)) > 0),
      CONSTRAINT check_accounts_is_closed CHECK (is_closed IN (0, 1)),
      CONSTRAINT check_accounts_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  /// Details shared by `cash` (on-budget) and `asset` (off-budget) accounts.
  /// The interest columns are all-or-nothing: all NULL means physical cash,
  /// all set means a demand deposit. `earned_interest_enabled` only says
  /// whether interest is posted automatically, so turning it off keeps the
  /// details (it can be 1 only when they are set).
  static const String _cashAccounts =
      '''
    CREATE TABLE IF NOT EXISTS cash_accounts (
      account_id BLOB PRIMARY KEY,
      account_type TEXT NOT NULL,
      earned_interest_enabled INTEGER NOT NULL DEFAULT 0,
      annual_interest_rate REAL,
      withholding_tax REAL,
      required_daily_balance INTEGER,
      day_count_convention TEXT,
      payout_cycle TEXT,
      interest_start_date TEXT,
      interest_category_id BLOB,
      interest_category_type TEXT NOT NULL DEFAULT 'income',
      FOREIGN KEY (account_id, account_type) REFERENCES accounts (id, type) ON UPDATE CASCADE ON DELETE CASCADE,
      FOREIGN KEY (interest_category_id, interest_category_type) REFERENCES categories (id, type) ON UPDATE CASCADE ON DELETE RESTRICT,
      CONSTRAINT check_cash_accounts_account_type CHECK (account_type IN ('cash', 'asset')),
      CONSTRAINT check_cash_accounts_interest_category_type CHECK (interest_category_type = 'income'),
      CONSTRAINT check_cash_accounts_earned_interest_enabled CHECK (earned_interest_enabled IN (0, 1)),
      CONSTRAINT check_cash_accounts_annual_interest_rate CHECK (annual_interest_rate BETWEEN 0 AND 100),
      CONSTRAINT check_cash_accounts_withholding_tax CHECK (withholding_tax BETWEEN 0 AND 100),
      CONSTRAINT check_cash_accounts_required_daily_balance CHECK (required_daily_balance >= 0),
      CONSTRAINT check_cash_accounts_day_count_convention CHECK (day_count_convention IN ('actual_360', 'actual_365', 'actual_actual')),
      CONSTRAINT check_cash_accounts_payout_cycle CHECK (payout_cycle IN ('daily', 'monthly', 'quarterly', 'semi_annually', 'annually')),
      CONSTRAINT check_cash_accounts_interest_start_date CHECK (interest_start_date GLOB $_dateGlob),
      CONSTRAINT check_cash_accounts_earned_interest_attributes CHECK (
        (earned_interest_enabled = 0 AND annual_interest_rate IS NULL AND withholding_tax IS NULL AND required_daily_balance IS NULL
          AND day_count_convention IS NULL AND payout_cycle IS NULL AND interest_start_date IS NULL AND interest_category_id IS NULL) OR
        (annual_interest_rate IS NOT NULL AND withholding_tax IS NOT NULL AND required_daily_balance IS NOT NULL
          AND day_count_convention IS NOT NULL AND payout_cycle IS NOT NULL AND interest_start_date IS NOT NULL AND interest_category_id IS NOT NULL)
      )
    ) WITHOUT ROWID;
  ''';

  /// The billing due date is derived: statement day + grace period.
  static const String _creditAccounts = '''
    CREATE TABLE IF NOT EXISTS credit_accounts (
      account_id BLOB PRIMARY KEY,
      account_type TEXT NOT NULL DEFAULT 'credit',
      credit_limit INTEGER NOT NULL,
      statement_day INTEGER NOT NULL,
      payment_grace_period INTEGER NOT NULL,
      FOREIGN KEY (account_id, account_type) REFERENCES accounts (id, type) ON UPDATE CASCADE ON DELETE CASCADE,
      CONSTRAINT check_credit_accounts_account_type CHECK (account_type = 'credit'),
      CONSTRAINT check_credit_accounts_credit_limit CHECK (credit_limit > 0),
      CONSTRAINT check_credit_accounts_statement_day CHECK (statement_day BETWEEN 1 AND 31),
      CONSTRAINT check_credit_accounts_payment_grace_period CHECK (payment_grace_period BETWEEN 1 AND 31)
    ) WITHOUT ROWID;
  ''';

  /// General debts (e.g. owed to family or friends).
  static const String _liabilityAccounts =
      '''
    CREATE TABLE IF NOT EXISTS liability_accounts (
      account_id BLOB PRIMARY KEY,
      account_type TEXT NOT NULL DEFAULT 'liability',
      due_date TEXT,
      FOREIGN KEY (account_id, account_type) REFERENCES accounts (id, type) ON UPDATE CASCADE ON DELETE CASCADE,
      CONSTRAINT check_liability_accounts_account_type CHECK (account_type = 'liability'),
      CONSTRAINT check_liability_accounts_due_date CHECK (due_date GLOB $_dateGlob)
    ) WITHOUT ROWID;
  ''';

  /// Amortized debts. `principal_amount` is the original amount borrowed.
  /// The outstanding balance comes from transactions.
  static const String _loanAccounts =
      '''
    CREATE TABLE IF NOT EXISTS loan_accounts (
      account_id BLOB PRIMARY KEY,
      account_type TEXT NOT NULL DEFAULT 'loan',
      principal_amount INTEGER NOT NULL,
      initial_date TEXT NOT NULL,
      annual_contractual_rate REAL NOT NULL,
      loan_term_in_months INTEGER NOT NULL,
      payment_cycle TEXT NOT NULL,
      first_day_of_semi_monthly INTEGER,
      second_day_of_semi_monthly INTEGER,
      FOREIGN KEY (account_id, account_type) REFERENCES accounts (id, type) ON UPDATE CASCADE ON DELETE CASCADE,
      CONSTRAINT check_loan_accounts_account_type CHECK (account_type = 'loan'),
      CONSTRAINT check_loan_accounts_principal_amount CHECK (principal_amount > 0),
      CONSTRAINT check_loan_accounts_initial_date CHECK (initial_date GLOB $_dateGlob),
      CONSTRAINT check_loan_accounts_annual_contractual_rate CHECK (annual_contractual_rate BETWEEN 0 AND 100),
      CONSTRAINT check_loan_accounts_loan_term_in_months CHECK (loan_term_in_months > 0),
      CONSTRAINT check_loan_accounts_payment_cycle CHECK (payment_cycle IN ('weekly', 'bi_weekly', 'semi_monthly', 'monthly')),
      CONSTRAINT check_loan_accounts_semi_monthly_days CHECK (
        (payment_cycle = 'semi_monthly' AND first_day_of_semi_monthly IS NOT NULL AND second_day_of_semi_monthly IS NOT NULL
          AND first_day_of_semi_monthly BETWEEN 1 AND 31 AND second_day_of_semi_monthly BETWEEN 1 AND 31
          AND first_day_of_semi_monthly < second_day_of_semi_monthly) OR
        (payment_cycle <> 'semi_monthly' AND first_day_of_semi_monthly IS NULL AND second_day_of_semi_monthly IS NULL)
      )
    ) WITHOUT ROWID;
  ''';

  // ---------------------------------------------------------------------------
  // Plan: budgets and goals
  //
  // Funding is assigned from the money bag (see the `money_bag` view) and can be
  // moved between budgets, goals and the money bag. Spending is never stored;
  // it is derived from transactions.
  // ---------------------------------------------------------------------------

  static const String _monthlyBudgetAllocations =
      '''
    CREATE TABLE IF NOT EXISTS monthly_budget_allocations (
      id BLOB PRIMARY KEY,
      category_id BLOB NOT NULL,
      category_type TEXT NOT NULL DEFAULT 'expense',
      month TEXT NOT NULL,
      amount_funded INTEGER NOT NULL DEFAULT 0,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      $budgetAllocationsEndsBudgetColumn,
      $budgetAllocationsAmountReleasedColumn,
      UNIQUE (category_id, month),
      FOREIGN KEY (category_id, category_type) REFERENCES categories (id, type) ON UPDATE CASCADE ON DELETE CASCADE,
      CONSTRAINT check_monthly_budget_allocations_id CHECK (length(id) = 16),
      CONSTRAINT check_monthly_budget_allocations_category_type CHECK (category_type = 'expense'),
      CONSTRAINT check_monthly_budget_allocations_month CHECK (month GLOB $_monthGlob),
      CONSTRAINT check_monthly_budget_allocations_amount_funded CHECK (amount_funded >= 0),
      CONSTRAINT check_monthly_budget_allocations_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  /// `variable` goals have only a target. `fixed` goals also have a
  /// contribution schedule (start date, period, term).
  static const String _goals =
      '''
    CREATE TABLE IF NOT EXISTS goals (
      id BLOB PRIMARY KEY,
      type TEXT NOT NULL,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      color INTEGER NOT NULL,
      amount_funded INTEGER NOT NULL DEFAULT 0,
      target_amount INTEGER NOT NULL,
      initial_date TEXT,
      contribution_period TEXT,
      first_day_of_semi_monthly INTEGER,
      second_day_of_semi_monthly INTEGER,
      goal_term_in_months INTEGER,
      achieved_at TEXT,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      CONSTRAINT check_goals_id CHECK (length(id) = 16),
      CONSTRAINT check_goals_type CHECK (type IN ('variable', 'fixed')),
      CONSTRAINT check_goals_name CHECK (length(trim(name)) > 0),
      CONSTRAINT check_goals_amount_funded CHECK (amount_funded >= 0),
      CONSTRAINT check_goals_target_amount CHECK (target_amount > 0),
      CONSTRAINT check_goals_initial_date CHECK (initial_date GLOB $_dateGlob),
      CONSTRAINT check_goals_contribution_period CHECK (contribution_period IN ('weekly', 'bi_weekly', 'semi_monthly', 'monthly')),
      CONSTRAINT check_goals_goal_term_in_months CHECK (goal_term_in_months > 0),
      CONSTRAINT check_goals_achieved_at CHECK (achieved_at GLOB $_dateGlob),
      CONSTRAINT check_goals_version CHECK (version >= 0),
      CONSTRAINT check_goals_fixed_attributes CHECK (
        (type = 'fixed' AND initial_date IS NOT NULL AND contribution_period IS NOT NULL AND goal_term_in_months IS NOT NULL) OR
        (type = 'variable' AND initial_date IS NULL AND contribution_period IS NULL AND goal_term_in_months IS NULL)
      ),
      CONSTRAINT check_goals_semi_monthly_days CHECK (
        (contribution_period = 'semi_monthly' AND first_day_of_semi_monthly IS NOT NULL AND second_day_of_semi_monthly IS NOT NULL
          AND first_day_of_semi_monthly BETWEEN 1 AND 31 AND second_day_of_semi_monthly BETWEEN 1 AND 31
          AND first_day_of_semi_monthly < second_day_of_semi_monthly) OR
        ((contribution_period IS NULL OR contribution_period <> 'semi_monthly') AND first_day_of_semi_monthly IS NULL AND second_day_of_semi_monthly IS NULL)
      )
    ) WITHOUT ROWID;
  ''';

  // ---------------------------------------------------------------------------
  // Transactions
  // ---------------------------------------------------------------------------

  /// Rules that create transactions automatically. A NULL `posting_cycle` is
  /// a one-time schedule (a transaction dated in the future). `start_at` and
  /// `next_occurrence_at` are local date-times: every occurrence keeps the
  /// start's time of day. `next_occurrence_at` is NULL (and `is_active` 0)
  /// once the schedule has finished.
  static const String _scheduledTransactions =
      '''
    CREATE TABLE IF NOT EXISTS scheduled_transactions (
      id BLOB PRIMARY KEY,
      type TEXT NOT NULL,
      source_account_id BLOB REFERENCES accounts (id) ON UPDATE CASCADE ON DELETE CASCADE,
      destination_account_id BLOB REFERENCES accounts (id) ON UPDATE CASCADE ON DELETE CASCADE,
      category_id BLOB REFERENCES categories (id) ON UPDATE CASCADE ON DELETE RESTRICT,
      description TEXT NOT NULL,
      amount INTEGER NOT NULL,
      note TEXT,
      posting_cycle TEXT,
      first_day_of_semi_monthly INTEGER,
      second_day_of_semi_monthly INTEGER,
      start_at TEXT NOT NULL,
      end_date TEXT,
      next_occurrence_at TEXT,
      is_active INTEGER NOT NULL DEFAULT 1,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      CONSTRAINT check_scheduled_transactions_id CHECK (length(id) = 16),
      CONSTRAINT check_scheduled_transactions_type CHECK (type IN ('inflow', 'outflow', 'transfer')),
      CONSTRAINT check_scheduled_transactions_type_validation CHECK (
        (type = 'inflow' AND source_account_id IS NULL AND destination_account_id IS NOT NULL AND category_id IS NOT NULL) OR
        (type = 'outflow' AND source_account_id IS NOT NULL AND destination_account_id IS NULL AND category_id IS NOT NULL) OR
        (type = 'transfer' AND source_account_id IS NOT NULL AND destination_account_id IS NOT NULL AND source_account_id <> destination_account_id)
      ),
      CONSTRAINT check_scheduled_transactions_amount CHECK (amount > 0),
      CONSTRAINT check_scheduled_transactions_posting_cycle CHECK (posting_cycle IN ('daily', 'weekly', 'bi_weekly', 'semi_monthly', 'monthly', 'quarterly', 'semi_annually', 'annually')),
      CONSTRAINT check_scheduled_transactions_semi_monthly_days CHECK (
        (posting_cycle = 'semi_monthly' AND first_day_of_semi_monthly IS NOT NULL AND second_day_of_semi_monthly IS NOT NULL
          AND first_day_of_semi_monthly BETWEEN 1 AND 31 AND second_day_of_semi_monthly BETWEEN 1 AND 31
          AND first_day_of_semi_monthly < second_day_of_semi_monthly) OR
        ((posting_cycle IS NULL OR posting_cycle <> 'semi_monthly') AND first_day_of_semi_monthly IS NULL AND second_day_of_semi_monthly IS NULL)
      ),
      CONSTRAINT check_scheduled_transactions_start_at CHECK (start_at GLOB $_localDateTimeGlob),
      CONSTRAINT check_scheduled_transactions_end_date CHECK (
        end_date IS NULL OR (posting_cycle IS NOT NULL AND end_date GLOB $_dateGlob AND end_date >= substr(start_at, 1, 10))
      ),
      CONSTRAINT check_scheduled_transactions_next_occurrence_at CHECK (next_occurrence_at GLOB $_localDateTimeGlob),
      CONSTRAINT check_scheduled_transactions_is_active CHECK (is_active IN (0, 1)),
      CONSTRAINT check_scheduled_transactions_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  /// Exactly one of `debit` (money out) or `credit` (money in) is set.
  ///
  /// `kind`:
  /// - `standard`: a normal income or expense, so a category is required.
  /// - `opening_balance`: the starting balance entered when an account is
  ///   created. At most one per account, uncategorized.
  /// - `transfer`: one leg of a row in `transfers`. Uncategorized between two
  ///   on-budget accounts; categorized when money crosses the budget boundary.
  ///
  /// `automation_fingerprint` is a deterministic SHA-256 hex digest of the
  /// automation rule plus its period (see `AutomationFingerprint`). It is
  /// UNIQUE, and an automated row's `id` is a UUID v5 derived from it, so two
  /// devices posting the same automated transaction offline produce the same
  /// row and the server can't end up with duplicates.
  ///
  /// `import_fingerprint` (version 3) marks a row imported from a bank
  /// statement: a SHA-256 hex digest of the account and the statement row (see
  /// `StatementFingerprint`), unique through `uq_transactions_import_fingerprint`
  /// so the same row can't be imported twice. The row's `id` is a UUID v5 of
  /// it. It is the last column because migrations add it with `ADD COLUMN`.
  static const String _transactions =
      '''
    CREATE TABLE IF NOT EXISTS transactions (
      id BLOB PRIMARY KEY,
      account_id BLOB NOT NULL REFERENCES accounts (id) ON UPDATE CASCADE ON DELETE RESTRICT,
      category_id BLOB REFERENCES categories (id) ON UPDATE CASCADE ON DELETE RESTRICT,
      kind TEXT NOT NULL DEFAULT 'standard',
      occurred_at TEXT NOT NULL,
      description TEXT NOT NULL,
      debit INTEGER,
      credit INTEGER,
      note TEXT,
      automation_type TEXT,
      automation_fingerprint TEXT UNIQUE,
      scheduled_transaction_id BLOB REFERENCES scheduled_transactions (id) ON UPDATE CASCADE ON DELETE SET NULL,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      $transactionsImportFingerprintColumn,
      CONSTRAINT check_transactions_id CHECK (length(id) = 16),
      CONSTRAINT check_transactions_kind CHECK (kind IN ('standard', 'opening_balance', 'transfer')),
      CONSTRAINT check_transactions_occurred_at CHECK (occurred_at GLOB $_localDateTimeGlob),
      CONSTRAINT check_transactions_amount CHECK (
        (debit IS NOT NULL AND debit > 0 AND credit IS NULL) OR
        (credit IS NOT NULL AND credit > 0 AND debit IS NULL)
      ),
      CONSTRAINT check_transactions_category CHECK (
        (kind = 'standard' AND category_id IS NOT NULL) OR
        (kind = 'opening_balance' AND category_id IS NULL) OR
        (kind = 'transfer')
      ),
      CONSTRAINT check_transactions_automation_type CHECK (automation_type IN ('earned_interest', 'scheduled_transaction')),
      CONSTRAINT check_transactions_automation CHECK (
        (automation_type IS NULL AND automation_fingerprint IS NULL AND scheduled_transaction_id IS NULL) OR
        (automation_type = 'earned_interest' AND automation_fingerprint IS NOT NULL AND scheduled_transaction_id IS NULL AND kind = 'standard') OR
        (automation_type = 'scheduled_transaction' AND automation_fingerprint IS NOT NULL AND kind <> 'opening_balance')
      ),
      CONSTRAINT check_transactions_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  /// Links the two legs of a transfer: source = debit leg, destination = credit
  /// leg. Delete a transfer by deleting both legs in one database transaction.
  static const String _transfers =
      '''
    CREATE TABLE IF NOT EXISTS transfers (
      id BLOB PRIMARY KEY,
      source_transaction_id BLOB NOT NULL UNIQUE REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE,
      destination_transaction_id BLOB NOT NULL UNIQUE REFERENCES transactions (id) ON UPDATE CASCADE ON DELETE CASCADE,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      CONSTRAINT check_transfers_id CHECK (length(id) = 16),
      CONSTRAINT check_transfers_distinct_legs CHECK (source_transaction_id <> destination_transaction_id),
      CONSTRAINT check_transfers_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  // ---------------------------------------------------------------------------
  // Reminders and notifications
  // ---------------------------------------------------------------------------

  /// The user's reminder preferences (synced). A row exists only when the user
  /// has set a reminder. Fire times are computed from the referenced record.
  /// `entity_id` is polymorphic: it points to an account, goal or scheduled
  /// transaction depending on `reminder_type`, and is cleaned up by triggers.
  static const String _reminders =
      '''
    CREATE TABLE IF NOT EXISTS reminders (
      id BLOB PRIMARY KEY,
      reminder_type TEXT NOT NULL,
      entity_id BLOB,
      is_enabled INTEGER NOT NULL DEFAULT 1,
      offset_days INTEGER NOT NULL DEFAULT 0,
      time_of_day TEXT NOT NULL DEFAULT '09:00',
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      CONSTRAINT check_reminders_id CHECK (length(id) = 16),
      CONSTRAINT check_reminders_reminder_type CHECK (reminder_type IN ('daily_log', 'credit_due', 'liability_due', 'loan_due', 'goal_funding', 'scheduled_transaction')),
      CONSTRAINT check_reminders_entity_id CHECK (
        (reminder_type = 'daily_log' AND entity_id IS NULL AND offset_days = 0) OR
        (reminder_type <> 'daily_log' AND entity_id IS NOT NULL)
      ),
      CONSTRAINT check_reminders_is_enabled CHECK (is_enabled IN (0, 1)),
      CONSTRAINT check_reminders_offset_days CHECK (offset_days BETWEEN 0 AND 14),
      CONSTRAINT check_reminders_time_of_day CHECK (time_of_day GLOB '[0-2][0-9]:[0-5][0-9]'),
      CONSTRAINT check_reminders_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  /// Device-local (never synced): maps a reminder occurrence to the integer
  /// id that flutter_local_notifications requires, with the text it was
  /// scheduled with. Once `fire_at` has passed, the row moves to the
  /// `notifications` inbox.
  ///
  /// `icon` + `color` are the notification's large icon (an
  /// `assets/icons/<icon>.svg` on `color`); `color` alone is the transfer
  /// glyph on that color; both NULL means no icon (the daily reminder).
  static const String _scheduledNotifications =
      '''
    CREATE TABLE IF NOT EXISTS scheduled_notifications (
      notification_id INTEGER PRIMARY KEY AUTOINCREMENT,
      reminder_id BLOB NOT NULL REFERENCES reminders (id) ON UPDATE CASCADE ON DELETE CASCADE,
      fire_at TEXT NOT NULL,
      title TEXT NOT NULL,
      body TEXT NOT NULL,
      payload TEXT,
      icon TEXT,
      color INTEGER,
      UNIQUE (reminder_id, fire_at),
      CONSTRAINT check_scheduled_notifications_fire_at CHECK (fire_at GLOB $_localDateTimeGlob),
      CONSTRAINT check_scheduled_notifications_art CHECK (icon IS NULL OR color IS NOT NULL)
    );
  ''';

  /// Device-local (never synced): the in-app notification inbox.
  static const String _notifications =
      '''
    CREATE TABLE IF NOT EXISTS notifications (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      body TEXT NOT NULL,
      payload TEXT,
      icon TEXT,
      color INTEGER,
      status TEXT NOT NULL DEFAULT 'delivered',
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      expires_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now', '+1 year')),
      CONSTRAINT check_notifications_status CHECK (status IN ('delivered', 'read')),
      CONSTRAINT check_notifications_art CHECK (icon IS NULL OR color IS NOT NULL)
    );
  ''';

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  /// The signed-in user's profile: one row (added in version 2). `email` is
  /// read-only in the app; `name` can be edited and is synced.
  static const String _profile = profileTable;

  /// The `profile` table, public so migrations can create it.
  static const String profileTable =
      '''
    CREATE TABLE IF NOT EXISTS profile (
      id BLOB PRIMARY KEY,
      name TEXT NOT NULL,
      email TEXT NOT NULL,
      version INTEGER NOT NULL DEFAULT 0,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      CONSTRAINT check_profile_id CHECK (length(id) = 16),
      CONSTRAINT check_profile_name CHECK (length(trim(name)) > 0),
      CONSTRAINT check_profile_version CHECK (version >= 0)
    ) WITHOUT ROWID;
  ''';

  // ---------------------------------------------------------------------------
  // Sync
  // ---------------------------------------------------------------------------

  /// Local changes waiting to be pushed to the server. Rows are written in the
  /// same database transaction as the change and deleted once the server
  /// accepts them. At most one `pending` row per entity: later edits are
  /// merged into it (see `SyncOutbox`).
  static const String _syncOutbox = syncOutboxTable;

  /// The `sync_outbox` table, public so migrations can rebuild it.
  static const String syncOutboxTable =
      '''
    CREATE TABLE IF NOT EXISTS sync_outbox (
      operation_id BLOB PRIMARY KEY,
      operation_type TEXT NOT NULL,
      operation_status TEXT NOT NULL DEFAULT 'pending',
      entity_type TEXT NOT NULL,
      entity_id BLOB NOT NULL,
      payload TEXT,
      base_version INTEGER NOT NULL DEFAULT 0,
      attempts INTEGER NOT NULL DEFAULT 0,
      last_error TEXT,
      created_at TEXT NOT NULL DEFAULT $_utcNow,
      updated_at TEXT NOT NULL DEFAULT $_utcNow,
      CONSTRAINT check_sync_outbox_operation_type CHECK (operation_type IN ('insert', 'update', 'delete')),
      CONSTRAINT check_sync_outbox_operation_status CHECK (operation_status IN ('pending', 'processing', 'conflict', 'failed')),
      CONSTRAINT check_sync_outbox_entity_type CHECK (entity_type IN ('account', 'category', 'budget_allocation', 'goal', 'transaction', 'transfer', 'scheduled_transaction', 'reminder', 'profile', 'preferences')),
      CONSTRAINT check_sync_outbox_payload CHECK (
        (operation_type = 'delete' AND payload IS NULL) OR
        (operation_type <> 'delete' AND payload IS NOT NULL)
      ),
      CONSTRAINT check_sync_outbox_base_version CHECK (base_version >= 0),
      CONSTRAINT check_sync_outbox_attempts CHECK (attempts >= 0)
    ) WITHOUT ROWID;
  ''';

  /// Device-local (never synced): sync bookkeeping as key/value pairs. Holds
  /// `pull_cursor`, the last `GET /sync/changes` cursor whose changes are
  /// applied (added in version 4). Written in the same transaction as the
  /// pulled rows.
  static const String _syncState = syncStateTable;

  /// The `sync_state` table, public so migrations can create it.
  static const String syncStateTable = '''
    CREATE TABLE IF NOT EXISTS sync_state (
      key TEXT PRIMARY KEY,
      value INTEGER NOT NULL
    ) WITHOUT ROWID;
  ''';

  // ---------------------------------------------------------------------------
  // Indexes
  // ---------------------------------------------------------------------------

  /// Added to `transactions` in version 3 (see `DatabaseMigrations`).
  static const String transactionsImportFingerprintColumn =
      'import_fingerprint TEXT CONSTRAINT check_transactions_import_fingerprint '
      "CHECK (import_fingerprint IS NULL OR (kind = 'standard' AND automation_type IS NULL))";

  /// `monthly_budget_allocations.ends_budget` (schema version 6): the row
  /// marks a budget removed from its month on (funded 0). Earlier months keep
  /// their rows; the budget is listed in a month only while its latest row up
  /// to that month doesn't end it.
  static const String budgetAllocationsEndsBudgetColumn =
      'ends_budget INTEGER NOT NULL DEFAULT 0 CONSTRAINT check_monthly_budget_allocations_ends_budget '
      'CHECK (ends_budget IN (0, 1))';

  /// `monthly_budget_allocations.amount_released` (schema version 6): the
  /// unspent carry-over a removal gave back to the money bag (`money_bag`
  /// adds it back), so earlier months keep their own funding.
  static const String budgetAllocationsAmountReleasedColumn =
      'amount_released INTEGER NOT NULL DEFAULT 0 CONSTRAINT check_monthly_budget_allocations_amount_released '
      'CHECK (amount_released >= 0)';

  /// SQL for the first month of a budget's current period as seen from
  /// [month]: `''` (every earlier month counts) until the budget was removed,
  /// else the first funded month after its latest removal up to [month]
  /// (`'9999-99'` when there is none). [categoryId] and [month] are SQL
  /// expressions (a column or a parameter). The carry-over into [month] sums
  /// funding and spending from this month on.
  static String budgetPeriodStart(String categoryId, String month) =>
      '''
      (CASE WHEN EXISTS (
        SELECT 1 FROM monthly_budget_allocations e1
        WHERE e1.category_id = $categoryId AND e1.ends_budget = 1 AND e1.month <= $month
      ) THEN COALESCE((
        SELECT MIN(s.month) FROM monthly_budget_allocations s
        WHERE s.category_id = $categoryId AND s.ends_budget = 0 AND s.month > (
          SELECT MAX(e2.month) FROM monthly_budget_allocations e2
          WHERE e2.category_id = $categoryId AND e2.ends_budget = 1 AND e2.month <= $month
        )
      ), '9999-99') ELSE '' END)''';

  static const String transactionsImportFingerprintIndex =
      'CREATE UNIQUE INDEX IF NOT EXISTS uq_transactions_import_fingerprint ON transactions (import_fingerprint) '
      'WHERE import_fingerprint IS NOT NULL;';

  static const List<String> indexes = [
    'CREATE INDEX IF NOT EXISTS idx_transactions_account_occurred_at ON transactions (account_id, occurred_at);',
    'CREATE INDEX IF NOT EXISTS idx_transactions_category_occurred_at ON transactions (category_id, occurred_at);',
    "CREATE UNIQUE INDEX IF NOT EXISTS uq_transactions_opening_balance ON transactions (account_id) WHERE kind = 'opening_balance';",
    'CREATE INDEX IF NOT EXISTS idx_transactions_scheduled_transaction_id ON transactions (scheduled_transaction_id);',
    transactionsImportFingerprintIndex,
    'CREATE INDEX IF NOT EXISTS idx_scheduled_transactions_next_occurrence ON scheduled_transactions (is_active, next_occurrence_at);',
    "CREATE UNIQUE INDEX IF NOT EXISTS uq_reminders_type_entity ON reminders (reminder_type, ifnull(entity_id, x''));",
    "CREATE UNIQUE INDEX IF NOT EXISTS uq_sync_outbox_pending_entity ON sync_outbox (entity_type, entity_id) WHERE operation_status = 'pending';",
    'CREATE INDEX IF NOT EXISTS idx_sync_outbox_status_created_at ON sync_outbox (operation_status, created_at);',
  ];

  // ---------------------------------------------------------------------------
  // Views (derived values: never store these)
  // ---------------------------------------------------------------------------

  static const List<String> views = [_allAccountsView, _categoryMonthlySpendingView, _moneyBagView];

  /// Accounts flattened with their subtype details, derived balance and
  /// on-budget flag.
  static const String _allAccountsView = '''
    CREATE VIEW IF NOT EXISTS all_accounts AS
    SELECT
      a.id, a.type, a.name, a.icon, a.color, a.is_closed, a.version, a.created_at, a.updated_at,
      CASE WHEN a.type = 'cash' THEN 1 ELSE 0 END AS is_on_budget,
      COALESCE(b.balance, 0) AS balance,
      ca.earned_interest_enabled, ca.annual_interest_rate, ca.withholding_tax, ca.required_daily_balance,
      ca.day_count_convention, ca.payout_cycle, ca.interest_start_date, ca.interest_category_id,
      cr.credit_limit, cr.statement_day, cr.payment_grace_period,
      li.due_date,
      lo.principal_amount, lo.initial_date, lo.annual_contractual_rate, lo.loan_term_in_months,
      lo.payment_cycle, lo.first_day_of_semi_monthly, lo.second_day_of_semi_monthly
    FROM accounts a
    LEFT JOIN (
      SELECT account_id, COALESCE(SUM(credit), 0) - COALESCE(SUM(debit), 0) AS balance
      FROM transactions
      GROUP BY account_id
    ) b ON b.account_id = a.id
    LEFT JOIN cash_accounts ca ON ca.account_id = a.id
    LEFT JOIN credit_accounts cr ON cr.account_id = a.id
    LEFT JOIN liability_accounts li ON li.account_id = a.id
    LEFT JOIN loan_accounts lo ON lo.account_id = a.id;
  ''';

  /// Net spending per expense category per month on on-budget accounts.
  /// Refunds (credits) reduce spending.
  static const String _categoryMonthlySpendingView = '''
    CREATE VIEW IF NOT EXISTS category_monthly_spending AS
    SELECT
      t.category_id,
      substr(t.occurred_at, 1, 7) AS month,
      COALESCE(SUM(t.debit), 0) - COALESCE(SUM(t.credit), 0) AS amount_spent
    FROM transactions t
    JOIN accounts a ON a.id = t.account_id
    JOIN categories c ON c.id = t.category_id
    WHERE a.type = 'cash' AND c.type = 'expense'
    GROUP BY t.category_id, substr(t.occurred_at, 1, 7);
  ''';

  /// Money available to assign. Inflows are credits into on-budget cash
  /// accounts that are income-categorized or opening balances. Transfers
  /// between on-budget accounts are uncategorized and so excluded. Assigned
  /// budget and goal funding is subtracted.
  static const String _moneyBagView = '''
    CREATE VIEW IF NOT EXISTS money_bag AS
    SELECT
      (
        SELECT COALESCE(SUM(t.credit), 0)
        FROM transactions t
        JOIN accounts a ON a.id = t.account_id
        LEFT JOIN categories c ON c.id = t.category_id
        WHERE a.type = 'cash'
          AND t.credit IS NOT NULL
          AND (c.type = 'income' OR t.kind = 'opening_balance')
      )
      - (SELECT COALESCE(SUM(amount_funded - amount_released), 0) FROM monthly_budget_allocations)
      - (SELECT COALESCE(SUM(amount_funded), 0) FROM goals)
      AS amount;
  ''';

  // ---------------------------------------------------------------------------
  // Triggers
  // ---------------------------------------------------------------------------

  /// `reminders.entity_id` is polymorphic and has no FK, so clean it up here.
  static const List<String> triggers = [
    '''
    CREATE TRIGGER IF NOT EXISTS trg_accounts_delete_reminders AFTER DELETE ON accounts
    BEGIN
      DELETE FROM reminders WHERE entity_id = OLD.id;
    END;
    ''',
    '''
    CREATE TRIGGER IF NOT EXISTS trg_goals_delete_reminders AFTER DELETE ON goals
    BEGIN
      DELETE FROM reminders WHERE entity_id = OLD.id;
    END;
    ''',
    '''
    CREATE TRIGGER IF NOT EXISTS trg_scheduled_transactions_delete_reminders AFTER DELETE ON scheduled_transactions
    BEGIN
      DELETE FROM reminders WHERE entity_id = OLD.id;
    END;
    ''',
  ];
}
