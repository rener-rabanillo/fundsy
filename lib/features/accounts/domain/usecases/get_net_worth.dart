import 'package:money2/money2.dart';
import 'package:fundsy/features/accounts/domain/entities/net_worth.dart';
import 'package:fundsy/features/accounts/domain/repositories/account_repository.dart';

/// Totals every account's balance into a [NetWorth] (see there for how
/// accounts are split into assets and liabilities).
class GetNetWorth {
  const GetNetWorth(this._repository);

  final AccountRepository _repository;

  Future<NetWorth> call({required Currency currency}) async {
    final zero = Money.fromIntWithCurrency(0, currency);
    var assets = zero;
    var liabilities = zero;
    for (final account in await _repository.getAll()) {
      if (account.balance.isPositive) {
        assets += account.balance;
      } else if (account.balance.isNegative) {
        liabilities -= account.balance;
      }
    }
    return NetWorth(assets: assets, liabilities: liabilities);
  }
}
