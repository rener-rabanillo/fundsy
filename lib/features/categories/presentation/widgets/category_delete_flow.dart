import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Deletes [category] after asking the user, from the Categories screen or a
/// budget's page. Resolves to true when it was deleted.
///
/// A category without transactions is deleted after a confirmation (an
/// expense category's funding returns to the money bag). A category with
/// transactions can't be deleted: the dialog says so and offers to hide it
/// instead (its transactions stay; it leaves the lists).
Future<bool> deleteCategoryWithPrompt(BuildContext context, WidgetRef ref, Category category) async {
  final int count;
  try {
    count = await ref.read(countCategoryTransactionsProvider)(category.id);
  } catch (error) {
    if (context.mounted) showCategorySnackBar(context, categoryErrorMessage(context, error));
    return false;
  }
  if (!context.mounted) return false;

  if (count > 0) {
    await _offerToHide(
      context,
      ref,
      category,
      context.l10n.cannotDeleteHasTransactions(category.name, context.l10n.transactionCount(count)),
    );
    return false;
  }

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
  if (confirmed != true || !context.mounted) return false;

  try {
    await ref.read(deleteCategoryProvider)(category.id);
  } on DependencyException catch (error) {
    // Scheduled transactions or an account's interest still use it.
    if (context.mounted) await _offerToHide(context, ref, category, categoryErrorMessage(context, error));
    return false;
  } catch (error) {
    if (context.mounted) showCategorySnackBar(context, categoryErrorMessage(context, error));
    return false;
  }

  requestAutomationRun(ref);
  return true;
}

/// Says why [category] can't be deleted and, unless it's hidden already,
/// offers to hide it.
Future<void> _offerToHide(BuildContext context, WidgetRef ref, Category category, String message) async {
  if (category.isHidden) return showCannotDeleteCategory(context, message);

  final hide = await showDialog<bool>(
    context: context,
    builder: (context) => CategoryDialog(
      title: context.l10n.cannotDeleteCategory,
      message: '$message ${context.l10n.cannotDeleteHideInstead}',
      actions: [
        CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        CategoryDialogAction(label: context.l10n.hideCategory, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ),
  );
  if (hide != true || !context.mounted) return;

  try {
    await ref.read(hideCategoryProvider)(category.id, true);
    requestAutomationRun(ref);
  } catch (error) {
    if (context.mounted) showCategorySnackBar(context, categoryErrorMessage(context, error));
  }
}
