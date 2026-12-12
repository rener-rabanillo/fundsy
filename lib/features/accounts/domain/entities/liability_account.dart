part of 'account.dart';

/// A general debt (e.g. owed to family or friends), off-budget. The balance
/// is negative while there are amounts due.
final class LiabilityAccount extends Account {
  const LiabilityAccount({
    required super.id,
    required super.name,
    required super.icon,
    required super.color,
    required super.balance,
    super.isClosed,
    this.dueDate,
  }) : super(type: AccountType.liability);

  final DateTime? dueDate;
}
