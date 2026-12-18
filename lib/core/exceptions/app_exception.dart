/// What went wrong, so the presentation layer can word it in the user's
/// language (`AppException.message` stays English, for logs).
enum AppErrorCode {
  accountTypeLocked,
  accountHasTransactions,
  accountHasSchedules,
  categoryTypeLocked,
  categoryInUse,
  moneyBagShort,
  budgetShort,
  goalShort,
  onlyExpenseBudgets,
  budgetExists,
  budgetHasTransactions,
  accountClosedForSchedules,
  scheduleNeedsIncomeCategory,
  scheduleNeedsExpenseCategory,
  transferLegEdit,
  transferLegDelete,
  transactionKindLocked,
  transferWithinBudgetHasNoCategory,
  transferAcrossBudgetNeedsCategory,
  leavingBudgetNeedsExpense,
  enteringBudgetNeedsIncome,
  accountClosedForTransactions,
  receiptNoText,
  receiptUnreadable,
  receiptAiUnavailable,
  statementUnsupportedFile,
  statementTooLarge,
  statementUnreadable,
  statementNotReady,
  statementDuplicate,
  statementPdfPasswordRequired,
  statementPdfPasswordWrong,
  statementPdfNoText,
  statementPdfNoTable,
  categoryProtectedDelete,
  categoryProtectedRename,
  biometricNotEnrolled,
  biometricUnsupported,
  biometricLockedOut,
  serverUnavailable,
  offline,

  /// The server refused a request for a reason the app doesn't word on its
  /// own: shown as a generic "something went wrong".
  requestRefused,
  invalidCredentials,
  emailNotVerified,
  emailTaken,
  invalidEmail,
  invalidName,
  weakPassword,
  incorrectPassword,
  samePassword,
  resetExpired,
  invalidCode,
  tooManyRequests,
  sessionExpired,
  riskHistoryTooShort,
  chatQuotaExceeded,
}

/// Errors the presentation layer can show to the user. Switch over the sealed
/// hierarchy (or [code]) to pick a message or recovery action.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code, this.args = const {}});

  /// English, for logs and as a fallback.
  final String message;

  final AppErrorCode? code;

  /// Values the message needs, e.g. `{'count': 3}` or `{'account': 'Wallet'}`.
  final Map<String, Object> args;

  @override
  String toString() => message;
}

/// The record can't be deleted because other records reference it.
class DependencyException extends AppException {
  const DependencyException(super.message, {super.code, super.args});
}

/// Moving funds would make the money bag, a budget or a goal negative.
class InsufficientFundsException extends AppException {
  const InsufficientFundsException(super.message, {super.code, super.args});
}

/// The operation breaks a business rule that depends on stored data
/// (e.g. posting to a closed account, editing a transfer leg directly).
class RuleViolationException extends AppException {
  const RuleViolationException(super.message, {super.code, super.args});
}

/// A feature that needs the Fundsy server can't reach it: the device is
/// offline, or the server can't be reached or answered with an error.
class ServiceUnavailableException extends AppException {
  const ServiceUnavailableException(super.message, {this.offline = false})
    : super(code: offline ? AppErrorCode.offline : AppErrorCode.serverUnavailable);

  /// True when the device has no connection (as opposed to a server problem).
  final bool offline;
}

/// The server refused a sign-in, a sign-up, a verification code or an
/// account change (wrong password, email taken, too many attempts…).
class AuthException extends AppException {
  const AuthException(super.message, {required AppErrorCode super.code, super.args});
}

/// The user has used up an AI feature's allowance (the assistant chat's
/// daily tokens) until [resetsAt], in local time.
class QuotaExceededException extends AppException {
  QuotaExceededException(super.message, {required this.resetsAt})
    : super(code: AppErrorCode.chatQuotaExceeded, args: {'resetsAt': resetsAt});

  final DateTime resetsAt;
}
