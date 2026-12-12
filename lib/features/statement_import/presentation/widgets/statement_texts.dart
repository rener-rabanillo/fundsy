import 'package:material_ui/material_ui.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/l10n/l10n.dart';

String statementColumnLabel(BuildContext context, StatementColumn column) => switch (column) {
  StatementColumn.dateTime => context.l10n.statementColumnDateTime,
  StatementColumn.time => context.l10n.statementColumnTime,
  StatementColumn.description => context.l10n.statementColumnDescription,
  StatementColumn.debit => context.l10n.statementColumnDebit,
  StatementColumn.credit => context.l10n.statementColumnCredit,
  StatementColumn.category => context.l10n.statementColumnCategory,
};

/// The localized reason a heading row or record failed.
String statementIssueMessage(BuildContext context, StatementIssue issue) {
  final l10n = context.l10n;
  String arg(String key) => issue.args[key] ?? '';
  String column(String key) {
    final name = arg(key);
    final match = StatementColumn.values.where((column) => column.name == name).firstOrNull;
    return match == null ? name : statementColumnLabel(context, match);
  }

  return switch (issue.code) {
    StatementIssueCode.missingHeadings => l10n.statementIssueMissingHeadings(
      arg('columns')
          .split(',')
          .map((name) => StatementColumn.values.where((column) => column.name == name).firstOrNull)
          .nonNulls
          .map((column) => statementColumnLabel(context, column))
          .join(', '),
    ),
    StatementIssueCode.duplicateHeading => l10n.statementIssueDuplicateHeading(arg('heading')),
    StatementIssueCode.noRecords => l10n.statementIssueNoRecords,
    StatementIssueCode.tooManyRecords => l10n.statementIssueTooManyRecords(arg('max')),
    StatementIssueCode.dateTimeMissing => l10n.statementIssueDateTimeMissing,
    StatementIssueCode.dateTimeInvalid => l10n.statementIssueDateTimeInvalid(arg('value')),
    StatementIssueCode.dateTimeInFuture => l10n.statementIssueDateTimeInFuture,
    StatementIssueCode.descriptionMissing => l10n.statementIssueDescriptionMissing,
    StatementIssueCode.descriptionTooLong => l10n.statementIssueDescriptionTooLong(arg('max')),
    StatementIssueCode.amountMissing => l10n.statementIssueAmountMissing,
    StatementIssueCode.amountInBoth => l10n.statementIssueAmountInBoth,
    StatementIssueCode.amountInvalid => l10n.statementIssueAmountInvalid(column('column'), arg('value')),
    StatementIssueCode.amountNotPositive => l10n.statementIssueAmountNotPositive(column('column')),
    StatementIssueCode.categoryUnknown =>
      arg('type') == 'income'
          ? l10n.statementIssueIncomeCategoryUnknown(arg('name'))
          : l10n.statementIssueExpenseCategoryUnknown(arg('name')),
  };
}
