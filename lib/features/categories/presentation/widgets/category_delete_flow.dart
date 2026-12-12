import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/home/presentation/providers/home_providers.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';

/// Deletes [category] after asking the user, from the Categories screen or a
/// budget's page. Resolves to true when it was deleted.
///
/// A category without transactions is deleted after a confirmation (an
/// expense category's funding returns to the money bag). A category with
/// transactions first needs another category of the same type: its
/// transactions, scheduled transactions and budget funding move there, then
/// it is deleted.
Future<bool> deleteCategoryWithPrompt(BuildContext context, WidgetRef ref, Category category) async {
  final int count;
  try {
    count = await ref.read(countCategoryTransactionsProvider)(category.id);
  } catch (error) {
    if (context.mounted) showCategorySnackBar(context, categoryErrorMessage(context, error));
    return false;
  }
  if (!context.mounted) return false;

  String? replacementId;
  if (count == 0) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: context.l10n.deleteCategory,
        message: category.type == CategoryType.expense
            ? context.l10n.deleteCategoryNamedFunds(category.name)
            : context.l10n.deleteCategoryNamed(category.name),
        actions: [
          CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(
            label: context.l10n.commonDelete,
            isDestructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
  } else {
    final all = await ref.read(categoriesProvider.future);
    final others = all
        .where((other) => other.id != category.id && other.type == category.type && !other.isHidden)
        .toList(growable: false);
    if (!context.mounted) return false;
    if (others.isEmpty) {
      await showCannotDeleteCategory(
        context,
        context.l10n.cannotDeleteNeedsReplacement(
          category.name,
          context.l10n.transactionCount(count),
          category.type.l10nLabel(context).toLowerCase(),
        ),
      );
      return false;
    }
    replacementId = await showDialog<String>(
      context: context,
      builder: (context) => _MoveDataDialog(category: category, count: count, candidates: others),
    );
    if (replacementId == null) return false;
  }

  try {
    await ref.read(deleteCategoryProvider)(category.id, replacementId: replacementId);
  } on DependencyException catch (error) {
    if (context.mounted) await showCannotDeleteCategory(context, error.message);
    return false;
  } catch (error) {
    if (context.mounted) showCategorySnackBar(context, categoryErrorMessage(context, error));
    ref.invalidate(categoriesProvider);
    return false;
  }

  ref
    ..invalidate(categoriesProvider)
    ..invalidate(categoryProvider(category.id))
    ..invalidate(transactionEntriesProvider)
    ..invalidate(accountTransactionsProvider)
    ..invalidate(transactionProvider)
    ..invalidate(transactionEntryProvider)
    ..invalidate(accountsProvider)
    ..invalidate(homeSummaryProvider);
  invalidatePlanData(ref);
  return true;
}

/// Asks which category gets the data. Pops the chosen category id.
class _MoveDataDialog extends StatefulWidget {
  const _MoveDataDialog({required this.category, required this.count, required this.candidates});

  final Category category;
  final int count;
  final List<Category> candidates;

  @override
  State<_MoveDataDialog> createState() => _MoveDataDialogState();
}

class _MoveDataDialogState extends State<_MoveDataDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final expense = widget.category.type == CategoryType.expense;
    return CategoryDialog(
      title: context.l10n.moveDataBeforeDeleting,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              (expense ? context.l10n.moveDataBodyExpense : context.l10n.moveDataBody)(
                widget.category.name,
                context.l10n.transactionCount(widget.count),
              ),
              style: context.textStyles.bodyMedium!.copyWith(color: context.muted),
            ),
            const SizedBox(height: 16.0),
            DropdownButtonFormField<String>(
              initialValue: _selected,
              isExpanded: true,
              items: [
                for (final candidate in widget.candidates)
                  DropdownMenuItem(
                    value: candidate.id,
                    child: Row(
                      children: [
                        CategoryIcon(icon: candidate.icon, color: candidate.color, size: 24.0),
                        const SizedBox(width: 12.0),
                        Expanded(child: Text(candidate.name, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _selected = value),
              validator: (value) => value == null ? context.l10n.chooseCategory : null,
              dropdownColor: context.card,
              borderRadius: BorderRadius.circular(kFieldRadius),
              icon: Icon(Symbols.expand_more_rounded, color: context.muted),
              style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
              decoration: fieldDecoration(context, hint: context.l10n.moveToEllipsis),
            ),
          ],
        ),
      ),
      actions: [
        CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        CategoryDialogAction(
          label: context.l10n.moveAndDelete,
          isDestructive: true,
          onPressed: () {
            if (_formKey.currentState!.validate()) Navigator.of(context).pop(_selected);
          },
        ),
      ],
    );
  }
}
