import 'dart:typed_data';

import 'package:money2/money2.dart';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/budgets/domain/entities/budget.dart';

/// Read-only row produced by `BudgetLocalDatasource`.
class BudgetModel {
  const BudgetModel({
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    this.categoryIsHidden = false,
    required this.month,
    required this.amountFunded,
    required this.amountSpent,
    required this.carryOver,
  });

  final Uint8List categoryId;
  final String categoryName;
  final String categoryIcon;
  final int categoryColor;
  final bool categoryIsHidden;
  final String month;
  final int amountFunded;
  final int amountSpent;
  final int carryOver;

  factory BudgetModel.fromMap(Map<String, Object?> map) => BudgetModel(
    categoryId: map['category_id'] as Uint8List,
    categoryName: map['category_name'] as String,
    categoryIcon: map['category_icon'] as String,
    categoryColor: map['category_color'] as int,
    categoryIsHidden: map['category_is_hidden'] == 1,
    month: map['month'] as String,
    amountFunded: map['amount_funded'] as int,
    amountSpent: map['amount_spent'] as int,
    carryOver: map['carry_over'] as int,
  );

  Budget toEntity(Currency currency) => Budget(
    categoryId: DbCodecs.decodeId(categoryId),
    categoryName: categoryName,
    categoryIcon: categoryIcon,
    categoryColor: DbCodecs.decodeColor(categoryColor),
    categoryIsHidden: categoryIsHidden,
    month: DbCodecs.decodeMonth(month),
    amountFunded: DbCodecs.decodeMoney(amountFunded, currency),
    amountSpent: DbCodecs.decodeMoney(amountSpent, currency),
    carryOver: DbCodecs.decodeMoney(carryOver, currency),
  );
}
