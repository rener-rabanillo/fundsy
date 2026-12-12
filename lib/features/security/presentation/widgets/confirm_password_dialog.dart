import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Asks for the current password before a server-side security change.
/// Returns null when cancelled.
Future<String?> showConfirmPasswordDialog(BuildContext context, {required String title, required String message}) =>
    showDialog<String>(
      context: context,
      builder: (context) => _ConfirmPasswordDialog(title: title, message: message),
    );

class _ConfirmPasswordDialog extends StatefulWidget {
  const _ConfirmPasswordDialog({required this.title, required this.message});

  final String title;
  final String message;

  @override
  State<_ConfirmPasswordDialog> createState() => _ConfirmPasswordDialogState();
}

class _ConfirmPasswordDialogState extends State<_ConfirmPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_formKey.currentState!.validate()) Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CategoryDialog(
      title: widget.title,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.message),
            const SizedBox(height: 16.0),
            AppTextField(
              controller: _password,
              label: l10n.currentPassword,
              leadingIcon: Symbols.lock_rounded,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: (value) => (value ?? '').isEmpty ? l10n.currentPasswordRequired : null,
              onSubmitted: (_) => _confirm(),
            ),
          ],
        ),
      ),
      actions: [
        CategoryDialogAction(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
        CategoryDialogAction(label: l10n.commonOk, onPressed: _confirm),
      ],
    );
  }
}
