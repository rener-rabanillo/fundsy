import 'package:material_ui/material_ui.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';

/// The categories a first-time user starts with. Their ids are fixed (UUID v5
/// of `fundsy.default-category.<name>`), so every device creates the same
/// rows and the server can match them by id.
///
/// [earnedInterest] is protected: it's where every account's interest payout
/// is posted, so it can't be deleted and its name and type can't change (its
/// icon and color can). The others are ordinary categories once created.
enum DefaultCategory {
  earnedInterest('5d6b6f3b-a3b7-5d5c-96c4-4bde867d679b', CategoryType.income, 'ic_investment', Color(0xFF2E7D32)),
  commission('0fb5e15c-3466-5647-a919-776ccb56845f', CategoryType.income, 'ic_business', Color(0xFF00897B)),
  salary('d46416a8-4d4e-5226-9069-c2fdab96f576', CategoryType.income, 'ic_income', Color(0xFF43A047)),
  freelanceWork('413e4c1b-c7c2-5364-a300-9bd5d3f6e825', CategoryType.income, 'ic_work', Color(0xFF0277BD)),
  bills('89f9d011-7cc7-5fbf-8043-481c7a34c9e3', CategoryType.expense, 'ic_receipt', Color(0xFFE53935)),
  clothing('fb35d5e8-b981-57c2-b3cc-8b1bf93f1de3', CategoryType.expense, 'ic_clothing', Color(0xFFD81B60)),
  education('7afd8b44-e7da-5fc3-a65d-79b0c0941c3d', CategoryType.expense, 'ic_graduation', Color(0xFF5E35B1)),
  entertainment('4521b9bb-ad55-5916-905c-d983bf22f50e', CategoryType.expense, 'ic_internet', Color(0xFF8E24AA)),
  food('71ca7757-45ba-5670-8114-3cbbbe3a7dc4', CategoryType.expense, 'ic_food', Color(0xFFFB8C00)),
  groceries('92a06dd3-bc60-5f09-88d0-ea82d1ff513d', CategoryType.expense, 'ic_shopping', Color(0xFF7CB342)),
  transportation('a2069e00-d7c3-56b3-b2d4-a9374f631066', CategoryType.expense, 'ic_transportation', Color(0xFF1E88E5));

  const DefaultCategory(this.id, this.type, this.icon, this.color);

  final String id;
  final CategoryType type;
  final String icon;
  final Color color;

  /// The id of the protected Earned Interest category.
  static final String earnedInterestId = earnedInterest.id;

  /// True for a category that can't be deleted or renamed.
  static bool isProtected(String categoryId) => categoryId == earnedInterestId;

  Category toCategory(String name) =>
      Category(id: id, type: type, name: name, icon: icon, color: color, isHidden: false);
}
