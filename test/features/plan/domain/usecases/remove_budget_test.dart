import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';
import 'package:fundsy/features/plan/domain/usecases/remove_budget.dart';

import '../../../../helpers/fixtures.dart';

class _FakePlanRepository implements PlanRepository {
  final removed = <String>[];

  @override
  Future<Money> getMoneyBag() async => php(0);

  @override
  Future<void> moveFunds({required FundLocation from, required FundLocation to, required Money amount}) async {}

  @override
  Future<void> createBudget({required String categoryId, required YearMonth month, required Money amount}) async {}

  @override
  Future<Money> removeBudget(String categoryId, YearMonth month) async {
    removed.add(categoryId);
    return php(12500);
  }
}

void main() {
  test('removes the budget and reports what went back to the money bag', () async {
    final repository = _FakePlanRepository();

    expect(await RemoveBudget(repository)(foodId, YearMonth(2026, 12)), php(12500));
    expect(repository.removed, [foodId]);
  });

  test('refuses a missing category', () async {
    final repository = _FakePlanRepository();

    await expectLater(RemoveBudget(repository)(' ', YearMonth(2026, 12)), throwsArgumentError);
    expect(repository.removed, isEmpty);
  });
}
