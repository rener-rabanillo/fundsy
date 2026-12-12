---
paths:
  - "lib/features/**/domain/**"
  - "lib/core/exceptions/**"
---

# Domain layer rules

- **Pure Dart only.** No imports of `sqflite`, `dio`, `go_router`, `flutter_riverpod`, or anything under `data/` or `presentation/`. `material_ui` is allowed only for `Color`, `money2` only for `Fixed` (rates). Shared value types live in `lib/core/domain/`.
- **Entities** are immutable: a `const` constructor and `final` fields. IDs are UUID `String`s. Monetary values are **`Money`** from `money2` (never `double` or bare minor-unit `int`s), rates and percentages are `Fixed`, months are `YearMonth`, recurrences are `Frequency` (+ `SemiMonthlyDays`), and closed sets are enums with a `label` (plus `dbValue` when it differs from `name`).
- Polymorphic entities are a **`sealed class`** with subtypes in `part` files (e.g. `Account` → `CashAccount`, `CreditAccount`, …), so switches are exhaustive. Subtypes with a fixed type pass it to `super`.
- Model optional all-or-nothing groups as a nullable value object, so invalid combinations can't be built: `CashAccount.earnedInterest`, `Goal.schedule` (the goal type is derived from it).
- Derived values (balances, spent amounts, funded amounts) are read-only on entities and ignored by add/update.
- Keep a barrel file where a folder has several entry points (`entities.dart`).
- **Repositories** are `abstract interface class XRepository` with `Future`-returning methods that take and return entities and `String` ids.
- **Use cases**: one class per action, named with a verb (`AddAccount`, `HideCategory`, `CloseAccount`). Shape:
  ```dart
  class DoThing {
    const DoThing(this._repository);
    final ThingRepository _repository;
    Future<R> call(...) async { _validate(...); return _repository.x(...); }
  }
  ```
  Business validation lives in use cases, not widgets or datasources. Throw `ArgumentError` (with the parameter name) for invalid input. Shared rules live in `domain/validators/` (e.g. `AccountValidator`, `TransactionValidator`). Validate polymorphic types with an exhaustive `switch` over the sealed subtype. Recurrence rules go through `ScheduleValidator`.
- Validators that need stored data (does the account exist, is it closed, what type is the category?) depend on other features' **repository interfaces**, never their data layer.
- Domain invariants should match the DB CHECK constraints in `database_schema.dart` (e.g. `statementDay` 1–31, `creditLimit > 0`, loan fields required when type is loan). Validate in the use case so users get a friendly message instead of a SQLite constraint error.
- Financial math (interest accrual with day-count conventions, loan amortization, goal contribution schedules, budget rollovers) belongs in domain services or use cases and must use `Money`/`Fixed`, never `double`. Use `money2`'s operations (`multiplyByFixed`, `multipliedByPercentage`, `allocationTo`, …) instead of manual minor-unit math. Write unit tests for it.
- New error categories extend the sealed `AppException`, so the presentation layer can `switch` exhaustively over them.
