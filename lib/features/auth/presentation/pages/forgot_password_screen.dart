import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/auth/presentation/validators/auth_validators.dart';
import 'package:fundsy/features/auth/presentation/widgets/password_checklist.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

enum _Step { email, code, password }

/// `/forgot-password?email=`: three steps on one screen. The email (a reset
/// code is sent), the 6-digit code (it gives a single-use token), then the
/// new password twice. On success it pops back to the login form with the
/// email, so the user logs in with the new password. Back goes to the
/// previous step.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(text: widget.initialEmail ?? '');
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  _Step _step = _Step.email;
  bool _isSubmitting = false;
  bool _isResending = false;
  int _resendIn = 0;
  Timer? _timer;

  /// From the verified code; sent with the new password.
  String? _verificationToken;

  /// The last password the server refused as the current one, so the field
  /// shows why until it's changed.
  String? _rejectedPassword;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  String get _email => _emailController.text.trim();

  AuthController get _auth => ref.read(authControllerProvider.notifier);

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _startCountdown(Duration wait) {
    _timer?.cancel();
    setState(() => _resendIn = wait.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _resendIn = _resendIn > 0 ? _resendIn - 1 : 0);
      if (_resendIn == 0) timer.cancel();
    });
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  void _goTo(_Step step) => setState(() {
    _step = step;
    _isSubmitting = false;
  });

  /// Back from the code step returns to the email, from the password step to
  /// the code (the token is dropped: a new code gives a new one).
  void _back() {
    switch (_step) {
      case _Step.email:
        context.pop();
      case _Step.code:
        _timer?.cancel();
        _codeController.clear();
        _goTo(_Step.email);
      case _Step.password:
        _verificationToken = null;
        _passwordController.clear();
        _confirmController.clear();
        _codeController.clear();
        _goTo(_Step.code);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    try {
      switch (_step) {
        case _Step.email:
          final wait = await _auth.requestPasswordReset(_email);
          if (!mounted) return;
          _codeController.clear();
          _goTo(_Step.code);
          _startCountdown(wait);
        case _Step.code:
          _verificationToken = await _auth.verifyPasswordResetCode(_email, _codeController.text);
          if (!mounted) return;
          _timer?.cancel();
          _goTo(_Step.password);
        case _Step.password:
          await _auth.resetPassword(_verificationToken!, _passwordController.text);
          if (!mounted) return;
          _showMessage(context.l10n.passwordResetDone);
          if (context.canPop()) return context.pop(_email);
          context.goNamed('login');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _handleError(error);
    }
  }

  void _handleError(Object error) {
    switch (error) {
      case AuthException(code: AppErrorCode.samePassword):
        // The token is still good: only the password has to change.
        setState(() => _rejectedPassword = _passwordController.text);
        _formKey.currentState!.validate();
      case AuthException(code: AppErrorCode.resetExpired):
        // The 10-minute token expired or was used: start over with a new code.
        _verificationToken = null;
        _passwordController.clear();
        _confirmController.clear();
        _codeController.clear();
        _goTo(_Step.email);
      case AuthException(code: AppErrorCode.tooManyRequests, args: {'seconds': final int seconds})
          when _step == _Step.code:
        _startCountdown(Duration(seconds: seconds));
    }
    _showMessage(appErrorMessage(context, error));
  }

  Future<void> _resend() async {
    setState(() => _isResending = true);
    try {
      final wait = await _auth.requestPasswordReset(_email);
      if (!mounted) return;
      _codeController.clear();
      _startCountdown(wait);
      _showMessage(context.l10n.codeResent);
    } catch (error) {
      if (!mounted) return;
      _handleError(error);
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  String? _validateNewPassword(String? value) {
    if (value != null && value.isNotEmpty && value == _rejectedPassword) return context.l10n.errorSamePassword;
    return AuthFieldValidators(context.l10n).newPassword(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, subtitle) = switch (_step) {
      _Step.email => (l10n.forgotPasswordTitle, l10n.forgotPasswordSubtitle),
      _Step.code => (l10n.resetCodeTitle, l10n.resetCodeSubtitle(_email)),
      _Step.password => (l10n.newPasswordTitle, l10n.newPasswordSubtitle),
    };
    return PopScope(
      canPop: _step == _Step.email,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSubmitting) _back();
      },
      child: Scaffold(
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
                    Text(title, style: context.textStyles.headlineSmall!.copyWith(color: context.colors.onSurface)),
                    const SizedBox(height: 8.0),
                    Text(subtitle, style: context.textStyles.bodyLarge!.copyWith(color: context.muted)),
                    const SizedBox(height: 32.0),
                    ..._fields(),
                    const SizedBox(height: 32.0),
                    AppButton(
                      label: switch (_step) {
                        _Step.email => l10n.sendCode,
                        _Step.code => l10n.verifyCodeAction,
                        _Step.password => l10n.resetPasswordAction,
                      },
                      isLoading: _isSubmitting,
                      onPressed: _submit,
                    ),
                    if (_step == _Step.code) ...[
                      const SizedBox(height: 8.0),
                      Center(
                        child: AppTextButton(
                          icon: Symbols.refresh_rounded,
                          label: _resendIn > 0 ? l10n.resendCodeIn(_resendIn) : l10n.resendCode,
                          onPressed: _resendIn > 0 || _isResending || _isSubmitting ? null : _resend,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() {
    final l10n = context.l10n;
    final validators = AuthFieldValidators(l10n);
    return switch (_step) {
      _Step.email => [
        AppTextField(
          key: const ValueKey('reset-email'),
          controller: _emailController,
          label: l10n.profileEmail,
          hint: l10n.emailHint,
          leadingIcon: Symbols.mail_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          validator: validators.email,
          onSubmitted: (_) => _submit(),
        ),
      ],
      _Step.code => [
        AppTextField(
          key: const ValueKey('reset-code'),
          controller: _codeController,
          label: l10n.verificationCodeLabel,
          hint: l10n.verificationCodeHint,
          leadingIcon: Symbols.pin_rounded,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.oneTimeCode],
          autofocus: true,
          validator: (value) => _sixDigits.hasMatch(value?.trim() ?? '') ? null : l10n.verificationCodeRequired,
          onSubmitted: (_) => _submit(),
        ),
      ],
      _Step.password => [
        AppTextField(
          key: const ValueKey('reset-new-password'),
          controller: _passwordController,
          label: l10n.newPassword,
          hint: l10n.createPasswordHint,
          leadingIcon: Symbols.lock_rounded,
          isPassword: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          autofocus: true,
          validator: _validateNewPassword,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16.0),
        PasswordChecklist(password: _passwordController.text),
        const SizedBox(height: 20.0),
        AppTextField(
          key: const ValueKey('reset-confirm-password'),
          controller: _confirmController,
          label: l10n.confirmNewPassword,
          hint: l10n.reenterPasswordHint,
          leadingIcon: Symbols.lock_rounded,
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          validator: (value) => validators.confirmPassword(value, _passwordController.text),
          onSubmitted: (_) => _submit(),
        ),
      ],
    };
  }
}
