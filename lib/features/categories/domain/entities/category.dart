import 'package:material_ui/material_ui.dart';

enum CategoryType {
  income('Income'),
  expense('Expense');

  final String label;
  const CategoryType(this.label);
}

class Category {
  const Category({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    required this.color,
    required this.isHidden,
  });

  final String id;
  final CategoryType type;
  final String name;
  final String icon;
  final Color color;
  final bool isHidden;
}
