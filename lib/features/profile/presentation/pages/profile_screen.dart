import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/profile/domain/entities/user_profile.dart';
import 'package:fundsy/features/profile/domain/usecases/update_profile_name.dart';
import 'package:fundsy/features/profile/presentation/providers/profile_providers.dart';
import 'package:fundsy/features/profile/presentation/widgets/account_actions.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/profile`: the user's name (editable) and email (read-only), plus Reset
/// data and Delete account at the bottom left. Log out is in the drawer.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.drawerAccount)),
      body: ResponsiveCenter(
        child: profile.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              RetryMessage(message: l10n.profileLoadFailed, onRetry: () => ref.invalidate(profileProvider)),
          data: (profile) => profile == null
              ? PlaceholderView(
                  icon: Symbols.person_rounded,
                  title: l10n.profileMissing,
                  message: l10n.profileMissingMessage,
                )
              : _ProfileBody(profile: profile),
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerStatefulWidget {
  const _ProfileBody({required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends ConsumerState<_ProfileBody> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _email = TextEditingController(text: widget.profile.email);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  bool get _changed => _name.text.trim() != widget.profile.name;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(updateProfileNameProvider)(_name.text);
      if (mounted) showCategorySnackBar(context, l10n.profileNameSaved);
    } catch (_) {
      if (mounted) showCategorySnackBar(context, l10n.profileNameSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: AppSpacing.pagePadding,
              children: spaced([
                AppSection(
                  title: l10n.profileDetails,
                  children: [
                    AppTextField(
                      controller: _name,
                      label: l10n.profileName,
                      leadingIcon: Symbols.person_rounded,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.name],
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _save(),
                      validator: (value) {
                        final name = value?.trim() ?? '';
                        if (name.isEmpty) return l10n.profileNameRequired;
                        if (name.length > UpdateProfileName.maxLength) return l10n.profileNameTooLong;
                        return null;
                      },
                    ),
                    AppTextField(
                      controller: _email,
                      label: l10n.profileEmail,
                      leadingIcon: Symbols.mail_rounded,
                      hint: l10n.profileEmailReadOnly,
                      readOnly: true,
                    ),
                    CardLabel(l10n.profileEmailReadOnly),
                    AppButton(
                      label: l10n.commonSave,
                      isLoading: _saving,
                      onPressed: _changed && !_saving ? _save : null,
                    ),
                  ],
                ),
              ], AppSpacing.section),
            ),
          ),
        ),
        // Resetting and deleting erase everything, so they sit apart at the
        // bottom left, in red with warning icons.
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0.0, AppSpacing.page, AppSpacing.page),
            child: Wrap(
              spacing: 12.0,
              runSpacing: 12.0,
              children: [
                _DangerButton(
                  icon: Symbols.restart_alt_rounded,
                  label: l10n.resetData,
                  onPressed: () => confirmResetData(context, ref),
                ),
                _DangerButton(
                  icon: Symbols.person_remove_rounded,
                  label: l10n.deleteAccount,
                  onPressed: () => confirmDeleteAccount(context, ref),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A red outlined button for an action that erases data.
class _DangerButton extends StatelessWidget {
  const _DangerButton({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20.0),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: context.colors.error,
        side: BorderSide(color: context.colors.error),
        textStyle: context.textButtonStyle,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      ),
    );
  }
}
