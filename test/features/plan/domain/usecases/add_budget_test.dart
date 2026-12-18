import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';
import 'package:fundsy/features/plan/domain/usecases/add_budget.dart';

import '../../../../helpers/fixtures.dart';

class _FakePlanRepository implements PlanRepository {
  final created = <(String, YearMonth, Money)>[];

  @override
  Future<Money> getMoneyBag() async => php(0);

  @override
  Future<void> moveFunds({required FundLocation from, required FundLocation to, required Money amount}) async {}

  @override
  Future<void> createBudget({required String categoryId, required YearMonth month, required Money amount}) async =>
      created.add((categoryId, month, amount));

  @override
  Future<Money> removeBudget(String categoryId, YearMonth month) async => php(0);
}

void main() {
  late _FakePlanRepository repository;
  late AddBudget addBudget;
  final december = YearMonth(2026, 12);

  setUp(() {
    repository = _FakePlanRepository();
    addBudget = AddBudget(repository);
  });

  test('adds a budget with zero or more funds', () async {
    await addBudget(categoryId: foodId, month: december, amount: php(0));
    await addBudget(categoryId: 'bills', month: december, amount: php(150000));

    expect(repository.created, [(foodId, december, php(0)), ('bills', december, php(150000))]);
  });

  test('refuses a negative amount or a missing category', () async {
    await expectLater(addBudget(categoryId: foodId, month: december, amount: php(-1)), throwsArgumentError);
    await expectLater(addBudget(categoryId: ' ', month: december, amount: php(0)), throwsArgumentError);
    expect(repository.created, isEmpty);
  });
}
