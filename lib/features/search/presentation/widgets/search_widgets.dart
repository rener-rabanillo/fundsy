import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_list_card.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/plan/presentation/widgets/plan_widgets.dart';
import 'package:fundsy/features/search/domain/entities/search_result.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';

IconData searchKindIcon(SearchKind kind) => switch (kind) {
  SearchKind.accounts => Symbols.wallet_rounded,
  SearchKind.categories => Symbols.category_rounded,
  SearchKind.goals => Symbols.savings_rounded,
  SearchKind.transactions => Symbols.payments_rounded,
};

/// Shown before anything is typed.
class SearchHint extends StatelessWidget {
  const SearchHint({super.key, required this.listening});

  final bool listening;

  @override
  Widget build(BuildContext context) => ListView(
    padding: AppSpacing.pagePadding,
    children: [
      const SizedBox(height: 48.0),
      Icon(listening ? Symbols.graphic_eq_rounded : Symbols.search_rounded, size: 40.0, color: context.muted),
      const SizedBox(height: 8.0),
      Text(
        listening ? context.l10n.searchListeningHint : context.l10n.searchIdleHint,
        textAlign: TextAlign.center,
        style: context.bodyText.copyWith(color: context.muted),
      ),
    ],
  );
}

/// Names that match what's typed so far. The first row searches for the text
/// as typed; tapping any row searches for it.
class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({super.key, required this.query, required this.suggestions, required this.onSelected});

  final String query;
  final List<SearchSuggestion> suggestions;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final others = suggestions.where((s) => s.text.toLowerCase() != query.toLowerCase());
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      children: [
        _SuggestionRow(
          icon: Symbols.search_rounded,
          text: query,
          label: context.l10n.search,
          onTap: () => onSelected(query),
        ),
        for (final suggestion in others)
          _SuggestionRow(
            icon: searchKindIcon(suggestion.kind),
            text: suggestion.text,
            label: suggestion.kind.l10nLabel(context),
            onTap: () => onSelected(suggestion.text),
          ),
        if (suggestions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: 16.0),
            child: Text(context.l10n.noMatchesYet, style: context.bodyText.copyWith(color: context.muted)),
          ),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.icon, required this.text, required this.label, required this.onTap});

  final IconData icon;
  final String text;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page, vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20.0, color: context.muted),
          const SizedBox(width: 16.0),
          Expanded(child: CardTitle(text)),
          const SizedBox(width: 8.0),
          CardLabel(label),
          const SizedBox(width: 8.0),
          Icon(Symbols.north_west_rounded, size: 16.0, color: context.muted),
        ],
      ),
    ),
  );
}

/// The results of a submitted search: kind chips (All, Accounts, Categories,
/// Goals, Transactions) when they span more than one kind, then the matches,
/// in sections under "All".
class SearchResultsView extends ConsumerWidget {
  const SearchResultsView({super.key, required this.results, required this.kind, required this.onKindSelected});

  final SearchResults results;

  /// The selected chip; null is "All".
  final SearchKind? kind;
  final ValueChanged<SearchKind?> onKindSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (results.isEmpty) {
      return ListView(
        padding: AppSpacing.pagePadding,
        children: [
          const SizedBox(height: 48.0),
          Icon(Symbols.search_off_rounded, size: 40.0, color: context.muted),
          const SizedBox(height: 8.0),
          Text(
            context.l10n.noResultsFor(results.query),
            textAlign: TextAlign.center,
            style: context.bodyText.copyWith(color: context.muted),
          ),
        ],
      );
    }

    final kinds = results.kinds;
    final selected = kinds.contains(kind) ? kind : null;
    return ListView(
      padding: AppSpacing.pagePadding,
      children: spaced([
        if (kinds.length > 1)
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: [
              ChoiceChip(
                label: Text(context.l10n.allCount('${results.total}')),
                selected: selected == null,
                onSelected: (_) => onKindSelected(null),
              ),
              for (final k in kinds)
                ChoiceChip(
                  label: Text(context.l10n.labelCount(k.l10nLabel(context), '${results.of(k).length}')),
                  selected: selected == k,
                  onSelected: (_) => onKindSelected(k),
                ),
            ],
          ),
        if (selected == null)
          for (final k in kinds)
            AppSection(title: k.l10nLabel(context), children: [for (final hit in results.of(k)) _HitTile(hit)])
        else
          AppSection(
            title: selected.l10nLabel(context),
            children: [for (final hit in results.of(selected)) _HitTile(hit)],
          ),
      ], AppSpacing.section),
    );
  }
}

/// One match, drawn like it is elsewhere in the app; tapping opens it.
class _HitTile extends ConsumerWidget {
  const _HitTile(this.hit);

  final SearchHit hit;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (hit) {
    AccountHit(:final account) => AccountListCard(
      account: account,
      onTap: () => context.pushNamed('account-details', pathParameters: {'id': account.id}),
    ),
    CategoryHit(:final category) => ListItemCard(
      leading: CategoryIcon(icon: category.icon, color: category.color),
      title: category.name,
      label: [category.type.l10nLabel(context), if (category.isHidden) context.l10n.hidden].join(' · '),
      dimmed: category.isHidden,
      onTap: () => context.pushNamed('edit-category', pathParameters: {'id': category.id}),
    ),
    GoalHit(:final goal) => GoalCard(
      goal: goal,
      onTap: () => context.pushNamed('goal-details', pathParameters: {'id': goal.id}),
    ),
    TransactionHit(:final entry) => TransactionEntryTile(
      entry: entry,
      accounts: {for (final account in ref.watch(accountsProvider).value ?? const []) account.id: account},
      categories: {for (final category in ref.watch(categoriesProvider).value ?? const []) category.id: category},
      onTap: () => context.pushNamed('transaction-details', pathParameters: {'id': entry.id}),
    ),
  };
}

/// Covers the whole screen while dictation is listening: a pulsing
/// microphone in the middle and "Listening..." at the bottom. It absorbs
/// every tap; the search screen removes it when listening ends.
class ListeningOverlay extends StatefulWidget {
  const ListeningOverlay({super.key});

  @override
  State<ListeningOverlay> createState() => _ListeningOverlayState();
}

class _ListeningOverlayState extends State<ListeningOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The scrim is dark in both themes, so the text uses the light text
    // color of dark surfaces.
    const onScrim = AppColors.onDarkSurface;
    const micSize = 96.0;
    return Semantics(
      liveRegion: true,
      label: context.l10n.listening,
      child: Stack(
        children: [
          ModalBarrier(dismissible: false, color: context.colors.scrim.withValues(alpha: 0.72)),
          Center(
            child: SizedBox.square(
              dimension: micSize * 2,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) {
                  final t = Curves.easeOut.transform(_pulse.value);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // A ring that grows and fades out, like sound.
                      Container(
                        width: micSize * (1.0 + t),
                        height: micSize * (1.0 + t),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.accent.withValues(alpha: 0.35 * (1.0 - t)),
                        ),
                      ),
                      child!,
                    ],
                  );
                },
                child: Container(
                  width: micSize,
                  height: micSize,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: context.accent),
                  child: Icon(Symbols.mic_rounded, fill: 1.0, size: 48.0, color: context.onAccent),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.page,
            right: AppSpacing.page,
            bottom: AppSpacing.page + MediaQuery.paddingOf(context).bottom + 24.0,
            child: Text(
              context.l10n.listeningEllipsis,
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium!.copyWith(color: onScrim, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
