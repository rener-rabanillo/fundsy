import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/auth/presentation/validators/auth_validators.dart';
import 'package:fundsy/features/security/domain/usecases/security_usecases.dart';
import 'package:fundsy/features/security/presentation/providers/security_providers.dart';
import 'package:fundsy/features/security/presentation/widgets/security_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Resolves to true when the password was changed.
Future<bool> showChangePasswordSheet(BuildContext context) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.card,
    builder: (context) => const _ChangePasswordSheet(),
  );
  return changed ?? false;
}

class _ChangePasswordSheet extends ConsumerStatefulWidget {
  const _ChangePasswordSheet();

  @override
  ConsumerState<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ChangePassword(ref.read(securityRepositoryProvider))(
        currentPassword: _current.text,
        newPassword: _new.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = securityErrorMessage(context, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: spaced([
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.changePassword, style: context.headingStyle),
                  CardLabel(l10n.changePasswordDescription, maxLines: 3),
                ],
              ),
              AppTextField(
                controller: _current,
                label: l10n.currentPassword,
                leadingIcon: Symbols.lock_rounded,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                validator: (value) => (value ?? '').isEmpty ? l10n.currentPasswordRequired : null,
              ),
              AppTextField(
                controller: _new,
                label: l10n.newPassword,
                leadingIcon: Symbols.lock_reset_rounded,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: (value) {
                  final invalid = AuthFieldValidators(l10n).newPassword(value);
                  if (invalid != null) return invalid;
                  return value == _current.text ? l10n.passwordSameAsCurrent : null;
                },
              ),
              AppTextField(
                controller: _confirm,
                label: l10n.confirmNewPassword,
                leadingIcon: Symbols.lock_reset_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (value) => value != _new.text ? l10n.passwordsDontMatch : null,
              ),
              if (_error != null) Text(_error!, style: context.bodyText.copyWith(color: context.colors.error)),
              AppButton(label: l10n.changePassword, isLoading: _saving, onPressed: _submit),
            ], 16.0),
          ),
        ),
      ),
    );
  }
}
