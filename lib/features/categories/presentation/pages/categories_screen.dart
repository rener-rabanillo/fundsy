import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_delete_flow.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// Income and expense categories in two tabs (side by side, without tabs,
/// from 840 wide). The app bar's add button opens the form for the selected
/// tab's type.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayoutBuilder(
      breakpoint: Breakpoints.twoPane,
      phone: (context) => const _TabbedCategories(),
      tablet: (context) => const _SideBySideCategories(),
    );
  }
}

/// Narrow screens: one tab per type.
class _TabbedCategories extends StatelessWidget {
  const _TabbedCategories();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: CategoryType.values.length,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.categories),
            actionsPadding: const EdgeInsets.only(right: 8.0),
            actions: [
              IconButton(
                tooltip: context.l10n.newCategory,
                icon: const Icon(Symbols.add_rounded),
                onPressed: () {
                  final type = CategoryType.values[DefaultTabController.of(context).index];
                  context.pushNamed('new-category', queryParameters: {'type': type.name});
                },
              ),
            ],
            bottom: TabBar(
              tabs: [for (final type in CategoryType.values) Tab(text: type.l10nLabel(context))],
              indicatorColor: context.accent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: context.accentForeground,
              unselectedLabelColor: context.muted,
              labelStyle: context.textButtonStyle,
              unselectedLabelStyle: context.textStyles.bodyLarge,
              dividerColor: context.outline,
              overlayColor: WidgetStatePropertyAll(context.accent.withValues(alpha: 0.08)),
            ),
          ),
          body: ResponsiveCenter(
            child: TabBarView(
              children: [
                for (final type in CategoryType.values) _CategoryList(type: type, padding: AppSpacing.pagePadding),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide screens (840 or more): every type in its own column, under its
/// title. The add button lets the form preselect nothing: the type is picked
/// there.
class _SideBySideCategories extends StatelessWidget {
  const _SideBySideCategories();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.categories),
        actionsPadding: const EdgeInsets.only(right: 8.0),
        actions: [
          IconButton(
            tooltip: context.l10n.newCategory,
            icon: const Icon(Symbols.add_rounded),
            onPressed: () => context.pushNamed('new-category'),
          ),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: ContentWidth.wide,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, type) in CategoryType.values.indexed) ...[
              if (index > 0) VerticalDivider(width: 1.0, thickness: 1.0, color: context.outline),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0.0),
                      child: SectionTitle(type.l10nLabel(context)),
                    ),
                    Expanded(
                      child: _CategoryList(
                        type: type,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.sectionTitleGap,
                          AppSpacing.page,
                          AppSpacing.page,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.type, required this.padding});

  final CategoryType type;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(categoriesProvider)
        .when(
          loading: () => Center(child: CircularProgressIndicator(color: context.accent)),
          error: (error, _) => _ErrorView(
            message: categoryErrorMessage(context, error),
            onRetry: () => ref.invalidate(categoriesProvider),
          ),
          data: (all) {
            final categories = all.where((category) => category.type == type).toList(growable: false);
            return RefreshIndicator(
              color: context.accent,
              onRefresh: () => ref.refresh(categoriesProvider.future),
              child: categories.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: constraints.maxHeight,
                          child: PlaceholderView(
                            icon: Symbols.category_rounded,
                            title: context.l10n.noCategoriesOfType(type.l10nLabel(context).toLowerCase()),
                            message: context.l10n.tapPlusToAdd,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: padding,
                      itemCount: categories.length,
                      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.listItem),
                      itemBuilder: (context, index) => _CategoryTile(category: categories[index]),
                    ),
            );
          },
        );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category});

  final Category category;

  Future<void> _toggleHidden(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(hideCategoryProvider)(category.id, !category.isHidden);
    } catch (error) {
      if (context.mounted) showCategorySnackBar(context, categoryErrorMessage(context, error));
    }
    requestAutomationRun(ref);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    if (await deleteCategoryWithPrompt(context, ref, category) && context.mounted) {
      showCategorySnackBar(context, context.l10n.categoryDeleted);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = category.isHidden;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.card),
      child: Row(
        children: [
          Opacity(
            opacity: hidden ? 0.4 : 1.0,
            child: CategoryIcon(icon: category.icon, color: category.color),
          ),
          const SizedBox(width: AppSpacing.cardIconGap),
          Expanded(child: CardTitle(category.name, color: hidden ? context.muted : null)),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: hidden ? context.l10n.showCategory : context.l10n.hideCategory,
            onPressed: () => _toggleHidden(context, ref),
            icon: Icon(hidden ? Symbols.visibility_off_rounded : Symbols.visibility_rounded, color: context.muted),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: context.l10n.editCategory,
            onPressed: () => context.pushNamed('edit-category', pathParameters: {'id': category.id}),
            icon: Icon(Symbols.edit_rounded, color: context.muted),
          ),
          // Earned Interest can't be deleted.
          if (!DefaultCategory.isProtected(category.id))
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: context.l10n.deleteCategory,
              onPressed: () => _delete(context, ref),
              icon: Icon(Symbols.delete_rounded, color: context.colors.error),
            ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RetryMessage(message: message, onRetry: onRetry),
    );
  }
}
