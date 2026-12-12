import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';

/// How much went to one expense category within a report range.
final class CategorySpending {
  const CategorySpending({
    required this.categoryId,
    required this.name,
    required this.icon,
    required this.color,
    required this.spent,
    required this.share,
  });

  final String categoryId;
  final String name;
  final String icon;
  final Color color;

  /// Debits minus refunds. Always positive (categories with nothing spent
  /// are left out of the ranking).
  final Money spent;

  /// [spent] as a fraction (0–1, six decimals) of everything spent in the
  /// range.
  final Fixed share;
}

/// Expense categories ranked from most to least spent.
final class MostSpentCategories {
  const MostSpentCategories({required this.range, required this.categories, required this.totalSpent});

  final ReportRange range;
  final List<CategorySpending> categories;

  /// The sum of every ranked category's spending.
  final Money totalSpent;

  bool get isEmpty => categories.isEmpty;
}
