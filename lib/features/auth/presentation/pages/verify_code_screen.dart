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
import 'package:fundsy/features/auth/domain/entities/auth_entities.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// The `/verify` route's query parameters for [challenge]: `email`,
/// `purpose` (`verify-email` | `two-factor`) and `resend` (seconds).
Map<String, String> verificationQuery(VerificationChallenge challenge) => {
  'email': challenge.email,
  'purpose': switch (challenge.purpose) {
    VerificationPurpose.verifyEmail => 'verify-email',
    VerificationPurpose.twoFactor => 'two-factor',
  },
  'resend': '${challenge.resendAfter.inSeconds}',
};

/// The challenge in `/verify`'s query parameters, or null when they're unusable.
VerificationChallenge? challengeFromQuery(Map<String, String> query) {
  final email = query['email'];
  final purpose = switch (query['purpose']) {
    'verify-email' => VerificationPurpose.verifyEmail,
    'two-factor' => VerificationPurpose.twoFactor,
    _ => null,
  };
  if (email == null || email.isEmpty || purpose == null) return null;
  final resend = int.tryParse(query['resend'] ?? '') ?? 60;
  return VerificationChallenge(
    email: email,
    purpose: purpose,
    resendAfter: Duration(seconds: resend.clamp(0, 600)),
  );
}

/// `/verify`: enter the 6-digit code emailed to finish a sign-up or a
/// two-factor sign-in. The signed-in redirect takes the user Home.
class VerifyCodeScreen extends ConsumerStatefulWidget {
  const VerifyCodeScreen({super.key, required this.challenge});

  final VerificationChallenge challenge;

  @override
  ConsumerState<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends ConsumerState<VerifyCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  late VerificationChallenge _challenge = widget.challenge;
  bool _isSubmitting = false;
  bool _isResending = false;
  int _resendIn = 0;
  Timer? _timer;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  @override
  void initState() {
    super.initState();
    _startCountdown(_challenge.resendAfter);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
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

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appErrorMessage(context, error))));
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    // Logging in again after the session expired: go back to where the user
    // was (the login form decides), instead of starting over at Home.
    final reauthenticating = ref.read(authControllerProvider);
    try {
      await ref.read(authControllerProvider.notifier).verifyCode(_challenge, _codeController.text);
      if (!mounted) return;
      if (reauthenticating && context.canPop()) return context.pop(true);
      context.go('/home');
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showError(error);
    }
  }

  Future<void> _resend() async {
    setState(() => _isResending = true);
    try {
      final challenge = await ref.read(authControllerProvider.notifier).resendCode(_challenge);
      if (!mounted) return;
      _challenge = challenge;
      _codeController.clear();
      _startCountdown(challenge.resendAfter);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.codeResent)));
    } catch (error) {
      if (!mounted) return;
      if (error case AuthException(args: {'seconds': final int seconds})) {
        _startCountdown(Duration(seconds: seconds));
      }
      _showError(error);
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (_challenge.purpose) {
      VerificationPurpose.verifyEmail => l10n.verifyEmailTitle,
      VerificationPurpose.twoFactor => l10n.twoFactorCodeTitle,
    };
    return Scaffold(
      appBar: AppBar(),
      body: ResponsiveCenter(
        maxWidth: ContentWidth.auth,
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
              children: [
                Text(title, style: context.textStyles.headlineSmall!.copyWith(color: context.colors.onSurface)),
                const SizedBox(height: 8.0),
                Text(
                  l10n.verifyCodeSubtitle(_challenge.email),
                  style: context.textStyles.bodyLarge!.copyWith(color: context.muted),
                ),
                const SizedBox(height: 32.0),
                AppTextField(
                  controller: _codeController,
                  label: l10n.verificationCodeLabel,
                  hint: l10n.verificationCodeHint,
                  leadingIcon: Symbols.pin_rounded,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  validator: (value) => _sixDigits.hasMatch(value?.trim() ?? '') ? null : l10n.verificationCodeRequired,
                  onSubmitted: (_) => _verify(),
                ),
                const SizedBox(height: 32.0),
                AppButton(label: l10n.verifyCodeAction, isLoading: _isSubmitting, onPressed: _verify),
                const SizedBox(height: 8.0),
                Center(
                  child: AppTextButton(
                    icon: Symbols.refresh_rounded,
                    label: _resendIn > 0 ? l10n.resendCodeIn(_resendIn) : l10n.resendCode,
                    onPressed: _resendIn > 0 || _isResending || _isSubmitting ? null : _resend,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
