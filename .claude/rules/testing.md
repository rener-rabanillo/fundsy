---
paths:
  - "test/**"
---

# Testing rules

- Mirror `lib/` under `test/`: `lib/features/accounts/domain/usecases/add_account.dart` → `test/features/accounts/domain/usecases/add_account_test.dart`.
- **Required coverage: domain + data layers.**
  - Use cases: valid input reaches the repository; invalid input throws `ArgumentError`. Cover each branch of the type `switch`.
  - Models: `fromEntity → toMap → fromMap → toEntity` round-trips back to an equal entity, for every subtype. Include null optional groups and money/rate precision.
  - Datasources: run against a real in-memory SQLite built from `DatabaseSchema.statements` so CHECK and FK constraints are exercised. Use `TestStore` (`test/helpers/test_database.dart`): it opens `AppDatabase(databaseFactory: databaseFactoryFfi, path: inMemoryDatabasePath)` and wires the real repositories, plus raw `rows`/`count`/`pendingOperation` helpers for legs, views and the sync outbox. Close it in `tearDown`. Await throw checks with `await expectLater(...)` so later assertions run after the failed write. Import `sqflite_common_ffi` with `show` only what you need: its `Transaction` clashes with the domain entity.
  - Financial calculations (interest, amortization, budgets, goals): table-driven tests with hand-verified expected values in minor units.
- Widget tests are optional. When written, wrap the widget in `ProviderScope` with overridden providers instead of real databases.
- Prefer hand-written fakes that implement the domain repository interfaces. Shared fakes and fixtures live in `test/helpers/` (`fakes.dart`, `fixtures.dart`). `fakes.dart` has `FakeAccountRepository`, `FakeCategoryRepository` and `FakeTransactionRepository` (applies `accountId`/`from`/`to` filters like the real one; transfers are read-only: add a `Transfer` to `transfers` and its two legs to `transactions`; transfer writes throw `UnimplementedError`). Ask before adding a mocking package (`mocktail`).
- For date-bounded logic, test the boundaries: the first instant of the period is included, the first instant of the next period is excluded (see `get_home_summary_test.dart`).
- Never compare money as `double`. Compare `Money` values built with the `php(minorUnits)` fixture helper (PHP, the CurrencySettings default).
- Run `flutter test test/core test/features` (the root `widget_test.dart` is a stale template).
- Run `flutter test` (or the specific file) and report the real pass/fail output before saying work is done.
