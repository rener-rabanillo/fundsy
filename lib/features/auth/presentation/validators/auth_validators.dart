import 'package:fundsy/l10n/app_localizations.dart';

/// The sign-up and log-in field rules, with messages in the user's language.
class AuthFieldValidators {
  const AuthFieldValidators(this._l10n);

  final AppLocalizations _l10n;

  /// Every rule a new password must meet, in display order.
  List<PasswordRequirement> get passwordRequirements => [
    PasswordRequirement(
      _l10n.passwordRuleLength('${AuthValidators.minPasswordLength}'),
      (value) => value.length >= AuthValidators.minPasswordLength,
    ),
    PasswordRequirement(_l10n.passwordRuleLowercase, AuthValidators._lowerCaseRegex.hasMatch),
    PasswordRequirement(_l10n.passwordRuleUppercase, AuthValidators._upperCaseRegex.hasMatch),
    PasswordRequirement(_l10n.passwordRuleNumber, AuthValidators._numberRegex.hasMatch),
    PasswordRequirement(_l10n.passwordRuleSpecial, AuthValidators._specialRegex.hasMatch),
  ];

  String? preferredName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return _l10n.validationPreferredNameRequired;
    if (trimmed.length < 2) return _l10n.validationNameTooShort;
    return null;
  }

  String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return _l10n.validationEmailRequired;
    if (!AuthValidators._emailRegex.hasMatch(trimmed)) return _l10n.validationEmailInvalid;
    return null;
  }

  String? loginPassword(String? value) => value == null || value.isEmpty ? _l10n.validationPasswordRequired : null;

  /// Requires every rule in [passwordRequirements].
  String? newPassword(String? value) {
    if (value == null || value.isEmpty) return _l10n.validationPasswordRequired;
    final missing = passwordRequirements.where((requirement) => !requirement.isMetBy(value));
    if (missing.isEmpty) return null;
    return _l10n.validationPasswordNeeds(missing.map((requirement) => requirement.label.toLowerCase()).join(', '));
  }

  String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return _l10n.validationConfirmPassword;
    if (value != password) return _l10n.validationPasswordsDontMatch;
    return null;
  }
}

/// The patterns and limits behind [AuthFieldValidators].
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

  static final RegExp _upperCaseRegex = RegExp('[A-Z]');
  static final RegExp _lowerCaseRegex = RegExp('[a-z]');
  static final RegExp _numberRegex = RegExp('[0-9]');
  static final RegExp _specialRegex = RegExp(r'[^A-Za-z0-9\s]');

  static const int minPasswordLength = 8;
}

/// One password rule, with a label the sign-up form can show as a checklist.
class PasswordRequirement {
  const PasswordRequirement(this.label, this._test);

  final String label;
  final bool Function(String value) _test;

  bool isMetBy(String value) => _test(value);
}
