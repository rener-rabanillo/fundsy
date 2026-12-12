import 'dart:typed_data';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';

/// Row-level form of a FundLocation.
sealed class FundLocationModel {
  const FundLocationModel();

  factory FundLocationModel.fromEntity(FundLocation location) => switch (location) {
    MoneyBagLocation() => const MoneyBagLocationModel(),
    BudgetLocation(:final categoryId, :final month) => BudgetLocationModel(
      DbCodecs.encodeId(categoryId),
      DbCodecs.encodeMonth(month),
    ),
    GoalLocation(:final goalId) => GoalLocationModel(DbCodecs.encodeId(goalId)),
  };
}

final class MoneyBagLocationModel extends FundLocationModel {
  const MoneyBagLocationModel();
}

final class BudgetLocationModel extends FundLocationModel {
  const BudgetLocationModel(this.categoryId, this.month);

  final Uint8List categoryId;

  /// `YYYY-MM`.
  final String month;
}

final class GoalLocationModel extends FundLocationModel {
  const GoalLocationModel(this.goalId);

  final Uint8List goalId;
}
