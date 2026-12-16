import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/auth/presentation/pages/verify_code_screen.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/features/auth/presentation/validators/auth_validators.dart';
import 'package:fundsy/features/auth/presentation/widgets/auth_prompt.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/login`. While the session is expired (the user is still in the app with
/// their local data) it's the "Log in again" form: the email is filled in,
/// there's no sign-up link, and success goes back to the previous screen.
/// Logging in to another account than the one whose data is on the device
/// asks first, because that data is erased.
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  /// Opened from inside the app to log in again after the session expired.
  late final bool _reauthenticating = ref.read(authControllerProvider);

  @override
  void initState() {
    super.initState();
    if (_reauthenticating) {
      ref.read(authControllerProvider.notifier).localAccountEmail().then((email) {
        if (mounted && email != null && _emailController.text.isEmpty) _emailController.text = email;
      });
    }
  }

  /// Asks before logging in to another account than [local]'s, whose data on
  /// this device (unsynced changes included) is erased.
  Future<bool> _confirmSwitch(String local) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: l10n.switchAccountTitle,
        message: l10n.switchAccountBody(local),
        actions: [
          CategoryDialogAction(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(
            label: l10n.switchAccountConfirm,
            isDestructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  /// Back to the screen that asked to log in again, or Home after a first
  /// sign-in or a switch to another account (the old screens showed its data).
  void _finish({required bool switchedAccount}) {
    if (_reauthenticating && !switchedAccount && context.canPop()) return context.pop();
    context.go('/home');
  }

  /// Opens the reset flow with the typed email. After a reset it comes back
  /// with the email, and the user logs in with the new password.
  Future<void> _forgotPassword() async {
    final typed = _emailController.text.trim();
    final email = await context.pushNamed<String>(
      'forgot-password',
      queryParameters: {if (typed.isNotEmpty) 'email': typed},
    );
    if (!mounted || email == null) return;
    _emailController.text = email;
    _passwordController.clear();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final email = _emailController.text;
    final local = await ref.read(authControllerProvider.notifier).localAccountEmail();
    if (!mounted) return;
    final switchedAccount = local != null && local.toLowerCase() != email.trim().toLowerCase();
    if (switchedAccount && (!await _confirmSwitch(local) || !mounted)) return;
    setState(() => _isSubmitting = true);
    try {
      final challenge = await ref
          .read(authControllerProvider.notifier)
          .logIn(email: email, password: _passwordController.text);
      if (!mounted) return;
      if (challenge == null) return _finish(switchedAccount: switchedAccount);
      setState(() => _isSubmitting = false);
      final verified = await context.pushNamed<bool>('verify-code', queryParameters: verificationQuery(challenge));
      if (verified == true && mounted) _finish(switchedAccount: switchedAccount);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final message = error is AppException ? appErrorMessage(context, error) : context.l10n.logInFailed;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ResponsiveCenter(
        maxWidth: ContentWidth.auth,
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
                children: [
                  Text(
                    _reauthenticating ? context.l10n.reauthTitle : context.l10n.welcomeBack,
                    style: context.textStyles.headlineSmall!.copyWith(color: context.colors.onSurface),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    _reauthenticating ? context.l10n.reauthSubtitle : context.l10n.logInSubtitle,
                    style: context.textStyles.bodyLarge!.copyWith(color: context.muted),
                  ),
                  const SizedBox(height: 32.0),
                  AppTextField(
                    controller: _emailController,
                    label: context.l10n.profileEmail,
                    hint: context.l10n.emailHint,
                    leadingIcon: Symbols.mail_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: AuthFieldValidators(context.l10n).email,
                  ),
                  const SizedBox(height: 20.0),
                  AppTextField(
                    controller: _passwordController,
                    label: context.l10n.passwordLabel,
                    hint: context.l10n.enterPasswordHint,
                    leadingIcon: Symbols.lock_rounded,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    validator: AuthFieldValidators(context.l10n).loginPassword,
                    onSubmitted: (_) => _submit(),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: _isSubmitting ? null : _forgotPassword,
                      style: TextButton.styleFrom(
                        foregroundColor: context.accentForeground,
                        textStyle: context.textButtonStyle,
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      ),
                      child: Text(context.l10n.forgotPassword),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  AppButton(label: context.l10n.logIn, isLoading: _isSubmitting, onPressed: _submit),
                  if (!_reauthenticating) ...[
                    const SizedBox(height: 8.0),
                    AuthPrompt(
                      message: context.l10n.noAccountPrompt,
                      actionLabel: context.l10n.signUp,
                      onPressed: () => context.pushReplacement('/signup'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
