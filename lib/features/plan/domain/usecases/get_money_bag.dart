import 'package:money2/money2.dart';
import 'package:fundsy/features/plan/domain/repositories/plan_repository.dart';

class GetMoneyBag {
  const GetMoneyBag(this._repository);

  final PlanRepository _repository;

  Future<Money> call() => _repository.getMoneyBag();
}
