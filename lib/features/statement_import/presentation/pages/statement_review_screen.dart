import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/core/widgets/track_bar.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_preview.dart';
import 'package:fundsy/features/statement_import/presentation/providers/statement_import_providers.dart';
import 'package:fundsy/features/statement_import/presentation/widgets/statement_texts.dart';
import 'package:fundsy/features/statement_import/presentation/widgets/statement_upload_sheet.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/accounts/:id/import`: every row of the uploaded statement with a green
/// check, a red cross and the reasons it failed, or a gray skip mark when it
/// was already imported. Confirm saves the new rows once they all passed.
class StatementReviewScreen extends ConsumerStatefulWidget {
  const StatementReviewScreen({super.key, required this.accountId});

  final String accountId;

  @override
  ConsumerState<StatementReviewScreen> createState() => _StatementReviewScreenState();
}

class _StatementReviewScreenState extends ConsumerState<StatementReviewScreen> {
  Category? _expense;
  Category? _income;
  bool _saving = false;

  Future<void> _chooseAnother() async {
    final uploaded = await showStatementUploadSheet(context, accountId: widget.accountId);
    if (uploaded && mounted) setState(() {});
  }

  Future<void> _confirm(StatementPreview preview) async {
    setState(() => _saving = true);
    final pending = ref.read(pendingStatementProvider.notifier);
    try {
      final import = await ref.read(importStatementProvider.future);
      final count = await import(
        widget.accountId,
        preview,
        expenseCategoryId: _expense?.id,
        incomeCategoryId: _income?.id,
      );
      requestAutomationRun(ref);
      if (!mounted) return;
      showCategorySnackBar(context, context.l10n.statementImported(count));
      context.pop();
      pending.clear();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCategorySnackBar(context, appErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pending = ref.watch(pendingStatementProvider);
    final preview = pending?.accountId == widget.accountId ? pending!.preview : null;
    final appBar = AppBar(title: Text(l10n.statementReviewTitle));

    if (preview == null) {
      return Scaffold(
        appBar: appBar,
        body: ResponsiveCenter(
          child: Column(
            children: [
              Expanded(
                child: PlaceholderView(
                  icon: Symbols.upload_file_rounded,
                  title: l10n.statementNothingTitle,
                  message: l10n.statementNothingBody,
                ),
              ),
              Padding(
                padding: AppSpacing.pagePadding,
                child: AppButton(label: l10n.statementChooseFile, onPressed: _chooseAnother),
              ),
            ],
          ),
        ),
      );
    }

    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    List<Category> visible(CategoryType type) =>
        categories.where((category) => category.type == type && !category.isHidden).toList(growable: false);
    final expenseNeeded = preview.needingDefault(EntrySide.debit);
    final incomeNeeded = preview.needingDefault(EntrySide.credit);
    final defaultsChosen = (expenseNeeded == 0 || _expense != null) && (incomeNeeded == 0 || _income != null);
    final canConfirm = preview.allPassed && defaultsChosen && !_saving;

    final summary = AppSection(
      title: l10n.statementSheetTitle,
      children: [
        ListItemCard(
          leading: const TintedIcon(icon: Symbols.description_rounded),
          title: preview.fileName,
          label: preview.skippedCount == 0
              ? l10n.statementSummary('${preview.passedCount}', '${preview.failedCount}')
              : l10n.statementSummarySkipped(
                  '${preview.passedCount}',
                  '${preview.failedCount}',
                  '${preview.skippedCount}',
                ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppTextButton(
            icon: Symbols.upload_file_rounded,
            label: l10n.statementChooseAnother,
            onPressed: _saving ? null : _chooseAnother,
          ),
        ),
      ],
    );

    // Asked for only once every record passed, so the failures come first.
    final defaults = !preview.allPassed || (expenseNeeded == 0 && incomeNeeded == 0)
        ? null
        : AppSection(
            title: l10n.statementDefaultCategories,
            children: [
              if (expenseNeeded > 0)
                _DefaultCategoryField(
                  label: l10n.statementDefaultExpense,
                  hint: l10n.statementPickExpense,
                  usage: l10n.statementDefaultUsage(expenseNeeded),
                  empty: l10n.statementNoExpenseCategories,
                  type: CategoryType.expense,
                  value: _expense,
                  items: visible(CategoryType.expense),
                  onChanged: _saving ? null : (category) => setState(() => _expense = category),
                ),
              if (incomeNeeded > 0)
                _DefaultCategoryField(
                  label: l10n.statementDefaultIncome,
                  hint: l10n.statementPickIncome,
                  usage: l10n.statementDefaultUsage(incomeNeeded),
                  empty: l10n.statementNoIncomeCategories,
                  type: CategoryType.income,
                  value: _income,
                  items: visible(CategoryType.income),
                  onChanged: _saving ? null : (category) => setState(() => _income = category),
                ),
            ],
          );

    return Scaffold(
      appBar: appBar,
      body: ResponsiveCenter(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0.0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    summary,
                    if (defaults != null) ...[const SizedBox(height: AppSpacing.section), defaults],
                    const SizedBox(height: AppSpacing.section),
                    SectionTitle(l10n.statementRecords),
                    const SizedBox(height: AppSpacing.sectionTitleGap),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0.0, AppSpacing.page, AppSpacing.page),
              sliver: SliverList.separated(
                itemCount: preview.records.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.listItem),
                itemBuilder: (context, index) =>
                    index == 0 ? _HeadingTile(preview: preview) : _RecordTile(record: preview.records[index - 1]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ResponsiveCenter(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.listItem, AppSpacing.page, AppSpacing.page),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!preview.allPassed || !defaultsChosen) ...[
                  Text(
                    preview.allPassed
                        ? l10n.statementPickDefaultsHint
                        : preview.nothingNew
                        ? l10n.statementNothingNew
                        : l10n.statementFixHint,
                    textAlign: TextAlign.center,
                    style: context.bodyText.copyWith(color: context.muted),
                  ),
                  const SizedBox(height: AppSpacing.listItem),
                ],
                AppButton(
                  label: l10n.statementConfirm(preview.newCount),
                  isLoading: _saving,
                  onPressed: canConfirm ? () => _confirm(preview) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DefaultCategoryField extends StatelessWidget {
  const _DefaultCategoryField({
    required this.label,
    required this.hint,
    required this.usage,
    required this.empty,
    required this.type,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final String usage;

  /// Shown instead of the dropdown when there are no categories of [type].
  final String empty;
  final CategoryType type;
  final Category? value;
  final List<Category> items;
  final ValueChanged<Category?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isEmpty) ...[
          FieldLabel(label),
          CardLabel(empty, maxLines: 3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppTextButton(
              icon: Symbols.add_circle_rounded,
              label: context.l10n.addCategory,
              onPressed: onChanged == null
                  ? null
                  : () => context.pushNamed('new-category', queryParameters: {'type': type.name}),
            ),
          ),
        ] else ...[
          LabeledDropdown<Category>(
            label: label,
            icon: Symbols.category_rounded,
            hint: hint,
            value: value,
            items: items,
            labelOf: (category) => category.name,
            onChanged: onChanged,
          ),
          const SizedBox(height: 4.0),
          CardLabel(usage, maxLines: 2),
        ],
      ],
    );
  }
}

/// Green check, red cross, or a muted skip mark for a row already imported.
class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.passed, this.skipped = false});

  final bool passed;
  final bool skipped;

  @override
  Widget build(BuildContext context) {
    if (skipped) return TintedIcon(icon: Symbols.do_not_disturb_on_rounded, fill: 1.0, color: context.muted);
    return TintedIcon(
      icon: passed ? Symbols.check_circle_rounded : Symbols.cancel_rounded,
      fill: 1.0,
      color: passed ? TrackColors.remaining : TrackColors.overspent,
    );
  }
}

class _Reasons extends StatelessWidget {
  const _Reasons(this.issues);

  final List<StatementIssue> issues;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final issue in issues)
          Text(
            statementIssueMessage(context, issue),
            style: context.cardLabelStyle.copyWith(color: context.colors.error),
          ),
      ],
    );
  }
}

class _HeadingTile extends StatelessWidget {
  const _HeadingTile({required this.preview});

  final StatementPreview preview;

  @override
  Widget build(BuildContext context) {
    final found = StatementColumn.values
        .where(preview.headings.contains)
        .map((column) => statementColumnLabel(context, column))
        .join(', ');
    return ListItemCard(
      leading: _StatusIcon(passed: preview.headingsPassed),
      title: context.l10n.statementHeadings,
      label: preview.headingRow == 0
          ? null
          : preview.headingsPassed
          ? context.l10n.statementRowWith('${preview.headingRow}', context.l10n.statementHeadingsFound(found))
          : context.l10n.statementRow('${preview.headingRow}'),
      footer: preview.headingsPassed ? null : _Reasons(preview.headingIssues),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});

  final StatementRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final amount = record.amount;
    final side = record.side;
    final occurredAt = record.occurredAt;
    final row = '${record.row}';
    final description = record.description;
    final skipped = record.alreadyImported;

    return ListItemCard(
      leading: _StatusIcon(passed: record.passed, skipped: skipped),
      title: description ?? l10n.statementRow(row),
      label: description == null
          ? null
          : skipped
          ? l10n.statementRowSkipped(row)
          : record.passed
          ? l10n.statementRowWith(row, record.category?.name ?? l10n.statementUsesDefault)
          : l10n.statementRow(row),
      trailing: amount == null && occurredAt == null
          ? null
          : ListItemTrailing(
              top: amount == null || side == null
                  ? const SizedBox.shrink()
                  : AmountText(
                      amount: amount,
                      prefix: side == EntrySide.debit ? '-' : '+',
                      alignment: AlignmentDirectional.centerEnd,
                      style: context.cardTitleStyle.copyWith(
                        color: context.signedAmountColor(isDebit: side == EntrySide.debit),
                      ),
                    ),
              bottom: occurredAt == null
                  ? null
                  : Text(formatEntryDate(occurredAt), maxLines: 1, style: context.cardLabelStyle),
            ),
      footer: record.passed || skipped ? null : _Reasons(record.issues),
      dimmed: skipped,
    );
  }
}
