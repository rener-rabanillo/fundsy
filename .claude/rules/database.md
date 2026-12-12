---
paths:
  - "lib/core/database/**"
  - "lib/core/sync/**"
  - "lib/features/**/data/**"
---

# Database & data layer rules

## Schema (`lib/core/database/database_schema.dart`)

The header comment of `DatabaseSchema` holds the authoritative conventions. Keep it accurate.

- Tables are **not** `STRICT`: the app must run on Android 8 (SQLite 3.18.2), so use only SQL that 3.18 supports (see CLAUDE.md → Known issues). Types are guarded by `DbCodecs` and CHECK constraints instead. Entity tables are `WITHOUT ROWID` with `id BLOB PRIMARY KEY` (UUID v7, `CHECK (length(id) = 16)`).
- Name every constraint `check_<table>_<column_or_rule>`. Enum domains are `CHECK (col IN (...))` with snake_case values that match each enum's `dbValue`.
- Booleans are `INTEGER` 0/1. Money is `INTEGER` minor units with **no currency column**. Rates are `REAL` between 0 and 100.
- Dates the user picks are local text: `YYYY-MM-DD` or `YYYY-MM-DDTHH:MM:SS` (no offset), each with a `GLOB` check. Audit timestamps are UTC with a trailing `Z`.
- Synced entities have `version`, `created_at` and `updated_at`. There is **no `archived_at`**: deletes are hard deletes and reach the server as outbox `delete` operations.
- **A CHECK that evaluates to NULL passes.** When a rule compares nullable columns (`BETWEEN`, `<`), add explicit `IS NOT NULL` terms (see `check_loan_accounts_semi_monthly_days`).
- Supertype/subtype tables use the composite-FK discriminator pattern: the parent has `UNIQUE (id, type)`, the child has `FOREIGN KEY (x_id, x_type) REFERENCES parent (id, type)` plus a CHECK on `x_type`. Used by `cash_accounts` / `credit_accounts` / `liability_accounts` / `loan_accounts`, budget allocations (expense categories only) and the interest category (income only).
- Optional attribute groups are all-or-nothing, enforced by a table CHECK (e.g. earned interest).
- **Never store derived values.** Balances come from `all_accounts`, spending from `category_monthly_spending`, and the money bag from `money_bag`. If a new derived value is needed, add a view.
- `transactions`: exactly one of `debit` (money out) / `credit` (money in). `kind` is `standard` (category required), `opening_balance` (no category, one per account) or `transfer` (a leg of `transfers`). Automated rows carry `automation_type` + a UNIQUE `automation_fingerprint` so they post idempotently. Insert them only after checking the fingerprint inside the transaction (so the outbox records only real inserts), with the row ID derived from it (`AutomationFingerprint.idFor`, UUID v5), never `IdGenerator`. Imported statement rows work the same way with `import_fingerprint` (partial unique index, standard non-automated rows only) and `StatementFingerprint.idFor`.
- `reminders.entity_id` is polymorphic. Triggers delete reminders when their account, goal or scheduled transaction is deleted, but datasources delete them explicitly through `SyncedTable('reminders')` first so the outbox sees it; the triggers are a safety net. Do the same for any new entity type a reminder can point to.
- `scheduled_transactions`: `posting_cycle` NULL = one-time; `start_at` / `next_occurrence_at` are local date-times; `next_occurrence_at` NULL + `is_active = 0` = finished. `end_date` only with a cycle.
- `PRAGMA foreign_keys = ON` is set in `onConfigure`. Don't remove it.

## Changing the schema

- `AppDatabase._databaseVersion` is `1` with only `onCreate`. Before the first release, edit the statements in place, and tell the user to reinstall or clear app data. After release, every change needs a version bump plus `onUpgrade`. Ask which phase the project is in if unsure.
- A schema change touches the table, the views that read it, the model's `fromMap`/`toMap`, the datasource and the tests. Update them together.
- Verify SQL against a real SQLite: once approved, use `sqflite_common_ffi` with `AppDatabase(databaseFactory: databaseFactoryFfi, path: inMemoryDatabasePath)`. Don't assume SQL is correct because the Dart compiles.

## Models (`data/models/`)

- A model mirrors column types exactly: `Uint8List` ids, `String` enums and dates, `int` booleans/money/colors, `double?` rates.
- Conversions are `fromMap`, `toMap()` (snake_case keys = column names), `fromEntity` and `toEntity()`. **Always encode and decode through `DbCodecs`** (ids, bools, `Money`, `Fixed` rates, colors, `Frequency`, dates, local date-times, months). `toEntity(Currency currency)` takes the app currency to build `Money` from minor units.
- Sealed entity families get a sealed model family in `part` files, with dispatching `fromMap`/`fromEntity` factories (see `AccountModel`).
- Read-only projections (e.g. `BudgetModel`) have only `fromMap` + `toEntity`.

## Datasources (`data/datasources/`)

- `XLocalDatasource(this._appDatabase, {SyncOutbox outbox = const SyncOutbox()})`. It deals in models and raw values, never entities.
- **Every write runs inside `await database.transaction((txn) async { ... })` and uses `txn` throughout.** Use `SyncedTable` for single-table entities: it bumps `version`, sets `updated_at` and records the outbox row. For multi-table entities (accounts), call `SyncOutbox` with a merged payload.
- Mutations return `bool` (row found). The repository turns `false` into `StateError('X not found: $id')`. Multi-step operations may throw `StateError` directly.
- **Delete = hard delete, guarded.** Count the referencing rows first and throw `DependencyException('X is used in N <things>.')`. Rows that cascade with it (e.g. a category's allocations, an account's opening balance) are deleted explicitly through `SyncedTable` so the outbox sees them.
- Business invariants that depend on stored state, and must hold under concurrency, are checked inside the transaction (e.g. `PlanLocalDatasource` checks funds before moving them). Throw an `AppException` subtype.
- Use parameterized queries only. Never interpolate values into SQL.

## Repositories (`data/repositories/`)

- `XRepositoryImpl implements XRepository`. It maps entities ↔ models (`String` ↔ BLOB ids via `DbCodecs`) and failure booleans → `StateError`. No SQL here.
- `SyncService` + `OutboxQueue` (`core/sync/`) push the outbox through `ApiSyncRemoteDatasource` (`POST /sync/push`, protocol in `../fundsy-api/.claude/rules/sync.md`). Pulls (`GET /sync/changes`) are applied by `SyncStore` (`core/sync/sync_store.dart`) following sync.md → "What the app must do": one transaction with deferred foreign keys, UPDATE-then-INSERT through the tables' column lists, deletes dependants-first with an explicit `RESTRICT` check (deferred keys would only fail at commit), the cursor in `sync_state`. Conflicts: newest edit wins (`resolveConflicts`). A new synced table needs an entry in its `_tables` / `_deleteOrder`.
