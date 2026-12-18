import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';
import 'package:fundsy/features/plan/domain/usecases/move_funds.dart';

import '../../../../helpers/fixtures.dart';

class _FakePlanRepository implements PlanRepository {
  final moves = <(FundLocation, FundLocation, Money)>[];

  @override
  Future<Money> getMoneyBag() async => php(0);

  @override
  Future<void> moveFunds({required FundLocation from, required FundLocation to, required Money amount}) async =>
      moves.add((from, to, amount));

  @override
  Future<void> createBudget({required String categoryId, required YearMonth month, required Money amount}) async {}

  @override
  Future<Money> removeBudget(String categoryId, YearMonth month) async => php(0);
}

void main() {
  late _FakePlanRepository repository;
  late MoveFunds moveFunds;
  final december = YearMonth(2026, 12);

  setUp(() {
    repository = _FakePlanRepository();
    moveFunds = MoveFunds(repository);
  });

  test('moves a positive amount between different locations', () async {
    await moveFunds(
      from: const MoneyBagLocation(),
      to: BudgetLocation(categoryId: 'food', month: december),
      amount: php(500000),
    );
    await moveFunds(
      from: BudgetLocation(categoryId: 'food', month: december),
      to: const GoalLocation('trip'),
      amount: php(1000),
    );
    expect(repository.moves, hasLength(2));
    expect(repository.moves.first.$3, php(500000));
  });

  test('rejects zero or negative amounts', () async {
    await expectLater(
      moveFunds(from: const MoneyBagLocation(), to: const GoalLocation('trip'), amount: php(0)),
      throwsArgumentError,
    );
    await expectLater(
      moveFunds(from: const MoneyBagLocation(), to: const GoalLocation('trip'), amount: php(-5)),
      throwsArgumentError,
    );
  });

  test('rejects moving to the same location', () async {
    await expectLater(
      moveFunds(
        from: BudgetLocation(categoryId: 'food', month: december),
        to: BudgetLocation(categoryId: 'food', month: YearMonth(2026, 12)),
        amount: php(1),
      ),
      throwsArgumentError,
    );
    expect(repository.moves, isEmpty);
  });

  test('rejects blank ids', () async {
    await expectLater(
      moveFunds(from: const MoneyBagLocation(), to: const GoalLocation(' '), amount: php(1)),
      throwsArgumentError,
    );
  });
}
