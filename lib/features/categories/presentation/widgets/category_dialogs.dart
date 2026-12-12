import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/error_messages.dart';

/// A user-facing message for an error thrown by a category use case.
String categoryErrorMessage(BuildContext context, Object error) =>
    appErrorMessage(context, error, notFound: context.l10n.errorCategoryNotFound);

void showCategorySnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}

/// Asks before deleting. Resolves to true when the user taps Delete.
Future<bool> confirmDeleteCategory(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => CategoryDialog(
      title: context.l10n.deleteCategory,
      message: context.l10n.deleteCategoryConfirm,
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
  return confirmed ?? false;
}

/// Explains why a category couldn't be deleted (e.g. it has transactions).
Future<void> showCannotDeleteCategory(BuildContext context, String message) {
  return showDialog<void>(
    context: context,
    builder: (context) => CategoryDialog(
      title: context.l10n.cannotDeleteCategory,
      message: message,
      actions: [CategoryDialogAction(label: context.l10n.commonOk, onPressed: () => Navigator.of(context).pop())],
    ),
  );
}

/// An [AlertDialog] in the app's card style (24px radius, Poppins text).
class CategoryDialog extends StatelessWidget {
  const CategoryDialog({super.key, required this.title, this.message, this.content, required this.actions});

  final String title;
  final String? message;
  final Widget? content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
      title: Text(title, style: context.textStyles.titleMedium!.copyWith(color: context.colors.onSurface)),
      content: content ?? Text(message ?? '', style: context.textStyles.bodyMedium!.copyWith(color: context.muted)),
      actionsPadding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
      actions: actions,
    );
  }
}

class CategoryDialogAction extends StatelessWidget {
  const CategoryDialogAction({super.key, required this.label, required this.onPressed, this.isDestructive = false});

  final String label;
  final VoidCallback onPressed;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isDestructive ? context.colors.error : context.accentForeground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
        textStyle: context.textButtonStyle,
      ),
      child: Text(label),
    );
  }
}
