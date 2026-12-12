import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/statement_import/presentation/providers/statement_import_providers.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Asks for a CSV or PDF bank statement, reads and validates it, and keeps
/// the result in [pendingStatementProvider]. Resolves to true once a file
/// was read (whether or not its records passed).
Future<bool> showStatementUploadSheet(BuildContext context, {required String accountId}) async {
  final uploaded = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.theme.scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.0))),
    builder: (context) => _StatementUploadSheet(accountId: accountId),
  );
  return uploaded ?? false;
}

class _StatementUploadSheet extends ConsumerStatefulWidget {
  const _StatementUploadSheet({required this.accountId});

  final String accountId;

  @override
  ConsumerState<_StatementUploadSheet> createState() => _StatementUploadSheetState();
}

class _StatementUploadSheetState extends ConsumerState<_StatementUploadSheet> {
  bool _reading = false;
  String? _error;

  Future<void> _choose() async {
    setState(() {
      _reading = true;
      _error = null;
    });
    try {
      final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['csv', 'pdf']);
      if (file == null) {
        if (mounted) setState(() => _reading = false);
        return;
      }
      final bytes = await file.readAsBytes();
      final previewStatement = await ref.read(previewStatementProvider.future);
      String? password;
      while (true) {
        try {
          final preview = await previewStatement(
            bytes,
            accountId: widget.accountId,
            fileName: file.name,
            password: password,
          );
          ref.read(pendingStatementProvider.notifier).set(widget.accountId, preview);
          if (mounted) Navigator.of(context).pop(true);
          return;
        } on RuleViolationException catch (error) {
          final needsPassword =
              error.code == AppErrorCode.statementPdfPasswordRequired ||
              error.code == AppErrorCode.statementPdfPasswordWrong;
          if (!needsPassword || !mounted) rethrow;
          password = await _askPassword(wrong: error.code == AppErrorCode.statementPdfPasswordWrong);
          if (password == null) {
            if (mounted) setState(() => _reading = false);
            return;
          }
        }
      }
    } on AppException catch (error) {
      if (mounted) {
        setState(() {
          _reading = false;
          _error = appErrorMessage(context, error);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _reading = false;
          _error = context.l10n.statementFileFailed;
        });
      }
    }
  }

  /// Asks for the PDF's password. Null when the user cancels.
  Future<String?> _askPassword({required bool wrong}) async {
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (context) {
        void submit() => Navigator.of(context).pop(controller.text.isEmpty ? null : controller.text);
        return CategoryDialog(
          title: context.l10n.statementPasswordTitle,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                wrong ? context.l10n.errorStatementPdfPasswordWrong : context.l10n.statementPasswordBody,
                style: context.bodyText.copyWith(color: wrong ? context.colors.error : context.muted),
              ),
              const SizedBox(height: AppSpacing.sectionTitleGap),
              AppTextField(
                controller: controller,
                label: context.l10n.statementPasswordLabel,
                leadingIcon: Symbols.lock_rounded,
                isPassword: true,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => submit(),
              ),
            ],
          ),
          actions: [
            CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop()),
            CategoryDialogAction(label: context.l10n.statementPasswordOpen, onPressed: submit),
          ],
        );
      },
    );
    controller.dispose();
    return password;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final columns = [
      (Symbols.event_rounded, l10n.statementColumnDateTime, l10n.statementColumnDateTimeHint),
      (Symbols.notes_rounded, l10n.statementColumnDescription, l10n.statementColumnDescriptionHint),
      (Symbols.arrow_upward_rounded, l10n.statementColumnDebit, l10n.statementColumnDebitHint),
      (Symbols.arrow_downward_rounded, l10n.statementColumnCredit, l10n.statementColumnCreditHint),
      (Symbols.category_rounded, l10n.statementColumnCategory, l10n.statementColumnCategoryHint),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 12.0, AppSpacing.page, AppSpacing.page),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40.0,
              height: 4.0,
              decoration: BoxDecoration(color: context.outline, borderRadius: BorderRadius.circular(2.0)),
            ),
          ),
          const SizedBox(height: 16.0),
          Text(
            l10n.statementSheetTitle,
            style: context.textStyles.titleMedium!.copyWith(
              fontWeight: FontWeight.w700,
              color: context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(l10n.statementSheetBody, style: context.bodyText.copyWith(color: context.muted)),
          const SizedBox(height: AppSpacing.section),
          Container(
            padding: const EdgeInsets.all(AppSpacing.card),
            decoration: BoxDecoration(color: context.fieldFill, borderRadius: BorderRadius.circular(24.0)),
            child: Column(
              children: [
                for (final (index, (icon, title, hint)) in columns.indexed) ...[
                  if (index > 0) const SizedBox(height: 12.0),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 20.0, color: context.accentForeground),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [CardTitle(title), CardLabel(hint, maxLines: 2)],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12.0),
            Text(_error!, style: context.bodyText.copyWith(color: context.colors.error)),
          ],
          const SizedBox(height: AppSpacing.section),
          AppButton(label: l10n.statementChooseFile, isLoading: _reading, onPressed: _choose),
        ],
      ),
    );
  }
}
