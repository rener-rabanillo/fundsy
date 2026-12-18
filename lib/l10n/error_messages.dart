import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';

import 'l10n.dart';

/// A user-facing message for an error thrown by a use case, in the app's
/// language. [notFound] words a [StateError] (the record is gone).
///
/// [ArgumentError]s come from domain validation, a backstop behind the forms'
/// own checks, so they get a generic message.
String appErrorMessage(BuildContext context, Object error, {String? notFound}) {
  final l10n = context.l10n;
  return switch (error) {
    AppException(:final code?, :final args) => _codeMessage(l10n, code, args),
    // `message` is English developer text: never shown.
    AppException() => l10n.commonSomethingWentWrong,
    ArgumentError() => l10n.errorCheckEntries,
    StateError() => notFound ?? l10n.errorRecordNotFound,
    _ => l10n.commonSomethingWentWrong,
  };
}

String _codeMessage(AppLocalizations l10n, AppErrorCode code, Map<String, Object> args) {
  int count() => args['count'] as int? ?? 0;
  String account() => args['account'] as String? ?? '';
  return switch (code) {
    AppErrorCode.accountTypeLocked => l10n.errorAccountTypeLocked,
    AppErrorCode.accountHasTransactions => l10n.errorAccountHasTransactions(count()),
    AppErrorCode.accountHasSchedules => l10n.errorAccountHasSchedules(count()),
    AppErrorCode.categoryTypeLocked => l10n.errorCategoryTypeLocked,
    AppErrorCode.categoryInUse => switch (args['usage']) {
      'scheduledTransactions' => l10n.errorCategoryInSchedules(count()),
      'earnedInterest' => l10n.errorCategoryInEarnedInterest(count()),
      _ => l10n.errorCategoryInTransactions(count()),
    },
    AppErrorCode.moneyBagShort => l10n.errorMoneyBagShort,
    AppErrorCode.budgetShort => l10n.errorBudgetShort,
    AppErrorCode.goalShort => l10n.errorGoalShort,
    AppErrorCode.onlyExpenseBudgets => l10n.errorOnlyExpenseBudgets,
    AppErrorCode.budgetExists => l10n.errorBudgetExists,
    AppErrorCode.budgetHasTransactions => l10n.errorBudgetHasTransactions(
      count(),
      DateFormat.yMMM().format(DateTime.parse('${args['month']}-01')),
    ),
    AppErrorCode.accountClosedForSchedules => l10n.errorAccountClosedForSchedules(account()),
    AppErrorCode.scheduleNeedsIncomeCategory => l10n.errorScheduleNeedsIncomeCategory,
    AppErrorCode.scheduleNeedsExpenseCategory => l10n.errorScheduleNeedsExpenseCategory,
    AppErrorCode.transferLegEdit => l10n.errorTransferLegEdit,
    AppErrorCode.transferLegDelete => l10n.errorTransferLegDelete,
    AppErrorCode.transactionKindLocked => l10n.errorTransactionKindLocked,
    AppErrorCode.transferWithinBudgetHasNoCategory => l10n.errorTransferWithinBudgetHasNoCategory,
    AppErrorCode.transferAcrossBudgetNeedsCategory => l10n.errorTransferAcrossBudgetNeedsCategory,
    AppErrorCode.leavingBudgetNeedsExpense => l10n.errorLeavingBudgetNeedsExpense,
    AppErrorCode.enteringBudgetNeedsIncome => l10n.errorEnteringBudgetNeedsIncome,
    AppErrorCode.accountClosedForTransactions => l10n.errorAccountClosedForTransactions(account()),
    AppErrorCode.receiptNoText => l10n.errorReceiptNoText,
    AppErrorCode.receiptUnreadable => l10n.errorReceiptUnreadable,
    AppErrorCode.receiptAiUnavailable => l10n.errorReceiptAiUnavailable,
    AppErrorCode.statementUnsupportedFile => l10n.errorStatementUnsupportedFile,
    AppErrorCode.statementTooLarge => l10n.errorStatementTooLarge,
    AppErrorCode.statementUnreadable => l10n.errorStatementUnreadable,
    AppErrorCode.statementNotReady => l10n.errorStatementNotReady,
    AppErrorCode.statementDuplicate => l10n.errorStatementDuplicate,
    AppErrorCode.statementPdfPasswordRequired => l10n.errorStatementPdfPasswordRequired,
    AppErrorCode.statementPdfPasswordWrong => l10n.errorStatementPdfPasswordWrong,
    AppErrorCode.statementPdfNoText => l10n.errorStatementPdfNoText,
    AppErrorCode.statementPdfNoTable => l10n.errorStatementPdfNoTable,
    AppErrorCode.categoryProtectedDelete => l10n.errorCategoryProtectedDelete,
    AppErrorCode.categoryProtectedRename => l10n.errorCategoryProtectedRename,
    AppErrorCode.biometricNotEnrolled => l10n.errorBiometricNotEnrolled,
    AppErrorCode.biometricUnsupported => l10n.errorBiometricUnsupported,
    AppErrorCode.biometricLockedOut => l10n.errorBiometricLockedOut,
    AppErrorCode.serverUnavailable => l10n.errorServerUnavailable,
    AppErrorCode.offline => l10n.errorNoInternet,
    AppErrorCode.requestRefused => l10n.commonSomethingWentWrong,
    AppErrorCode.invalidCredentials => l10n.errorInvalidCredentials,
    AppErrorCode.emailNotVerified => l10n.errorEmailNotVerified,
    AppErrorCode.emailTaken => l10n.errorEmailTaken,
    AppErrorCode.invalidEmail => l10n.errorInvalidEmail,
    AppErrorCode.invalidName => l10n.errorInvalidName,
    AppErrorCode.weakPassword => l10n.errorWeakPassword,
    AppErrorCode.incorrectPassword => l10n.errorIncorrectPassword,
    AppErrorCode.samePassword => l10n.errorSamePassword,
    AppErrorCode.resetExpired => l10n.errorResetExpired,
    AppErrorCode.invalidCode => l10n.errorInvalidCode,
    AppErrorCode.chatQuotaExceeded => l10n.errorChatQuotaExceeded(chatResetTime(args['resetsAt'])),
    AppErrorCode.tooManyRequests => switch (args['seconds']) {
      final int seconds when seconds > 0 => l10n.errorTooManyRequestsWait(seconds),
      _ => l10n.errorTooManyRequests,
    },
    AppErrorCode.sessionExpired => l10n.errorSessionExpired,
    AppErrorCode.riskHistoryTooShort => l10n.errorRiskHistoryTooShort,
  };
}

/// When a used-up allowance comes back: the time today ("3:45 PM"), or the
/// day and time otherwise ("Sun, Dec 13, 3:45 PM"), in the app's locale.
String chatResetTime(Object? resetsAt) {
  if (resetsAt is! DateTime) return '';
  final now = DateTime.now();
  final today = resetsAt.year == now.year && resetsAt.month == now.month && resetsAt.day == now.day;
  return (today ? DateFormat.jm() : DateFormat.MMMEd().add_jm()).format(resetsAt);
}
