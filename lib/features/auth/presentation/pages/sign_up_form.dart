import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/auth/presentation/pages/verify_code_screen.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/features/auth/presentation/validators/auth_validators.dart';
import 'package:fundsy/features/auth/presentation/widgets/password_checklist.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// Four-step sign up: preferred name, email, password, confirm password.
/// The bottom button says "Next" until the last step, then "Sign up". The
/// last step says that signing up means agreeing to the Privacy Policy
/// (a link to `/privacy-policy`, which is open while signed out).
class SignUpForm extends ConsumerStatefulWidget {
  const SignUpForm({super.key});

  @override
  ConsumerState<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends ConsumerState<SignUpForm> {
  static const int _stepCount = 4;

  List<({String title, String subtitle})> _steps(AppLocalizations l10n) => [
    (title: l10n.signUpStepNameTitle, subtitle: l10n.signUpStepNameSubtitle),
    (title: l10n.signUpStepEmailTitle, subtitle: l10n.signUpStepEmailSubtitle),
    (title: l10n.signUpStepPasswordTitle, subtitle: l10n.signUpStepPasswordSubtitle),
    (title: l10n.signUpStepConfirmTitle, subtitle: l10n.signUpStepConfirmSubtitle),
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  int _step = 0;
  bool _isSubmitting = false;

  bool get _isLastStep => _step == _stepCount - 1;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isLastStep) {
      setState(() => _step++);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      final challenge = await ref
          .read(authControllerProvider.notifier)
          .signUp(
            preferredName: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      context.pushNamed('verify-code', queryParameters: verificationQuery(challenge));
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final message = error is AppException ? appErrorMessage(context, error) : context.l10n.signUpFailed;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps(context.l10n)[_step];

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: context.l10n.back,
            onPressed: _back,
            icon: const Icon(Symbols.arrow_back_rounded),
          ),
        ),
        body: ResponsiveCenter(
          maxWidth: ContentWidth.auth,
          child: SafeArea(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
                      children: [
                        _StepProgress(current: _step, total: _stepCount),
                        const SizedBox(height: 24.0),
                        Text(
                          step.title,
                          style: context.textStyles.headlineSmall!.copyWith(color: context.colors.onSurface),
                        ),
                        const SizedBox(height: 8.0),
                        Text(step.subtitle, style: context.textStyles.bodyLarge!.copyWith(color: context.muted)),
                        const SizedBox(height: 32.0),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: KeyedSubtree(key: ValueKey(_step), child: _buildField()),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 16.0),
                    child: AppButton(
                      label: _isLastStep ? context.l10n.signUp : context.l10n.next,
                      isLoading: _isSubmitting,
                      onPressed: _next,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField() {
    return switch (_step) {
      0 => AppTextField(
        controller: _nameController,
        label: context.l10n.preferredName,
        hint: context.l10n.preferredNameHint,
        leadingIcon: Symbols.person_rounded,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.nickname],
        autofocus: true,
        validator: AuthFieldValidators(context.l10n).preferredName,
        onSubmitted: (_) => _next(),
      ),
      1 => AppTextField(
        controller: _emailController,
        label: context.l10n.profileEmail,
        hint: context.l10n.emailHint,
        leadingIcon: Symbols.mail_rounded,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.email],
        autofocus: true,
        validator: AuthFieldValidators(context.l10n).email,
        onSubmitted: (_) => _next(),
      ),
      2 => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _passwordController,
            label: context.l10n.passwordLabel,
            hint: context.l10n.createPasswordHint,
            leadingIcon: Symbols.lock_rounded,
            isPassword: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            autofocus: true,
            validator: AuthFieldValidators(context.l10n).newPassword,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _next(),
          ),
          const SizedBox(height: 16.0),
          PasswordChecklist(password: _passwordController.text),
        ],
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _confirmPasswordController,
            label: context.l10n.confirmPassword,
            hint: context.l10n.reenterPasswordHint,
            leadingIcon: Symbols.lock_rounded,
            isPassword: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            autofocus: true,
            validator: (value) => AuthFieldValidators(context.l10n).confirmPassword(value, _passwordController.text),
            onSubmitted: (_) => _next(),
          ),
          const SizedBox(height: 16.0),
          const _PrivacyAgreement(),
        ],
      ),
    };
  }
}

/// "By signing up to Fundsy, you agree to the app's Privacy Policy." with
/// "Privacy Policy" as a link to the policy screen.
class _PrivacyAgreement extends StatefulWidget {
  const _PrivacyAgreement();

  @override
  State<_PrivacyAgreement> createState() => _PrivacyAgreementState();
}

class _PrivacyAgreementState extends State<_PrivacyAgreement> {
  /// Stands in for the link inside the translated sentence, so each language
  /// can put the link where its grammar needs it.
  static const String _linkMarker = '\u0000';

  late final TapGestureRecognizer _openPolicy = TapGestureRecognizer()
    ..onTap = () => context.pushNamed('privacy-policy');

  @override
  void dispose() {
    _openPolicy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parts = l10n.signUpPrivacyAgreement(_linkMarker).split(_linkMarker);
    return Text.rich(
      TextSpan(
        style: context.textStyles.bodySmall!.copyWith(color: context.muted, height: 1.5),
        children: [
          TextSpan(text: parts.first),
          TextSpan(
            text: l10n.drawerPrivacyPolicy,
            recognizer: _openPolicy,
            mouseCursor: SystemMouseCursors.click,
            style: TextStyle(
              color: context.accentForeground,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
              decorationColor: context.accentForeground,
            ),
          ),
          if (parts.length > 1) TextSpan(text: parts.sublist(1).join()),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.stepOf('${current + 1}', '$total'),
          style: context.textStyles.bodySmall!.copyWith(color: context.muted),
        ),
        const SizedBox(height: 8.0),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.0),
          child: LinearProgressIndicator(
            value: (current + 1) / total,
            minHeight: 6.0,
            color: context.accent,
            backgroundColor: context.outline,
          ),
        ),
      ],
    );
  }
}
