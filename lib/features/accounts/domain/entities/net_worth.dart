import 'package:money2/money2.dart';

/// What the user has minus what they owe, across every account (on- and
/// off-budget, open or closed).
///
/// Each account counts by the sign of its balance: a positive balance is an
/// asset, a negative one a liability. So an overpaid credit card counts as
/// an asset and an overdrawn cash account as a liability, and
/// `netWorth == assets - liabilities` always holds.
final class NetWorth {
  const NetWorth({required this.assets, required this.liabilities});

  /// Sum of the positive balances.
  final Money assets;

  /// Sum of the negative balances, as a positive amount.
  final Money liabilities;

  Money get netWorth => assets - liabilities;
}
