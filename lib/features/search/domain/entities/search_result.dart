import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';

/// The kinds of things search finds, in the order results are shown.
enum SearchKind {
  accounts('Accounts'),
  categories('Categories'),
  goals('Goals'),
  transactions('Transactions');

  const SearchKind(this.label);

  final String label;
}

/// One item that matched a search.
sealed class SearchHit {
  const SearchHit();

  SearchKind get kind;

  /// The item's name (a transaction's description, or a fallback when blank).
  String get title;
}

final class AccountHit extends SearchHit {
  const AccountHit(this.account);

  final Account account;

  @override
  SearchKind get kind => SearchKind.accounts;

  @override
  String get title => account.name;
}

final class CategoryHit extends SearchHit {
  const CategoryHit(this.category);

  final Category category;

  @override
  SearchKind get kind => SearchKind.categories;

  @override
  String get title => category.name;
}

final class GoalHit extends SearchHit {
  const GoalHit(this.goal);

  final Goal goal;

  @override
  SearchKind get kind => SearchKind.goals;

  @override
  String get title => goal.name;
}

final class TransactionHit extends SearchHit {
  const TransactionHit(this.entry, this.title);

  final TransactionEntry entry;

  @override
  final String title;

  @override
  SearchKind get kind => SearchKind.transactions;
}

/// Everything a query matched, best matches first within each kind.
final class SearchResults {
  const SearchResults(this.query, this.hits);

  static const empty = SearchResults('', {});

  final String query;
  final Map<SearchKind, List<SearchHit>> hits;

  /// The kinds with at least one match, in [SearchKind] order.
  List<SearchKind> get kinds => [
    for (final kind in SearchKind.values)
      if (hits[kind]?.isNotEmpty ?? false) kind,
  ];

  List<SearchHit> of(SearchKind kind) => hits[kind] ?? const [];

  bool get isEmpty => kinds.isEmpty;

  int get total => hits.values.fold(0, (sum, list) => sum + list.length);
}

/// A completion offered while typing: tapping it searches for [text].
final class SearchSuggestion {
  const SearchSuggestion(this.text, this.kind);

  final String text;

  /// What [text] names (an account, a category, a goal or a transaction).
  final SearchKind kind;

  @override
  bool operator ==(Object other) => other is SearchSuggestion && other.text == text && other.kind == kind;

  @override
  int get hashCode => Object.hash(text, kind);
}
