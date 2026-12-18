import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/auth/presentation/widgets/session_expired.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/profile/presentation/providers/profile_providers.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Asks, uploads the changes still in the outbox, then logs out and erases
/// this device's data (the router then shows the onboarding screen). When
/// some changes couldn't be uploaded (offline, server down) it asks again
/// before erasing them.
Future<void> confirmLogOut(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => CategoryDialog(
      title: l10n.logOutConfirmTitle,
      message: l10n.logOutConfirmBody,
      actions: [
        CategoryDialogAction(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        CategoryDialogAction(label: l10n.logOut, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final unsent = await _whileBusy(
    context,
    title: l10n.logOutUploading,
    work: ref.read(automationControllerProvider.notifier).uploadNow,
  );
  if (!context.mounted) return;
  if (unsent != 0) {
    final eraseAnyway = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: l10n.logOutUnsyncedTitle,
        message: unsent == null ? null : l10n.logOutUnsyncedBody(unsent),
        actions: [
          CategoryDialogAction(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(
            label: l10n.logOutAnyway,
            isDestructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (eraseAnyway != true || !context.mounted) return;
  }

  final controller = ref.read(authControllerProvider.notifier);
  try {
    await _whileBusy(context, title: l10n.logOutInProgress, work: controller.logOut, rethrowErrors: true);
  } catch (_) {
    if (context.mounted) showCategorySnackBar(context, l10n.logOutFailed);
  }
}

/// Deletes the account on the server and erases this device's data, behind a
/// progress dialog (the first request after a quiet spell can be slow). It
/// can't be undone, so it is guarded:
/// - it needs a connection and a live login, and says so up front instead of
///   failing after the user confirmed;
/// - the user types the confirmation word (like Reset data) and the
///   account's password, which the server checks, so someone holding an
///   unlocked phone can't delete the account. A wrong password reopens the
///   dialog with the error under the field.
Future<void> confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  if (ref.read(sessionExpiredProvider)) {
    final logIn = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: l10n.deleteAccountLogInTitle,
        message: l10n.deleteAccountLogInBody,
        actions: [
          CategoryDialogAction(label: l10n.sessionExpiredNotNow, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(label: l10n.logIn, onPressed: () => Navigator.of(context).pop(true)),
        ],
      ),
    );
    if (logIn == true && context.mounted) openReauthentication(context);
    return;
  }
  if (!await ref.read(connectionMonitorProvider.notifier).isOnline()) {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => CategoryDialog(
        title: l10n.deleteAccountOfflineTitle,
        message: l10n.deleteAccountOfflineBody,
        actions: [CategoryDialogAction(label: l10n.commonOk, onPressed: () => Navigator.of(context).pop())],
      ),
    );
    return;
  }
  if (!context.mounted) return;

  // Read now: the screen (and its ref) is gone once the router leaves the app.
  final controller = ref.read(authControllerProvider.notifier);
  // Asked again, with the error under the field, while the password is wrong.
  var word = '';
  String? passwordError;
  while (true) {
    if (!context.mounted) return;
    final answer = await showDialog<_Confirmation>(
      context: context,
      builder: (context) => _TypeToConfirmDialog(
        title: l10n.deleteAccountTitle,
        body: l10n.deleteAccountBody,
        warning: l10n.deleteAccountWarning,
        word: l10n.deleteAccountConfirmWord,
        confirmLabel: l10n.commonDelete,
        askPassword: true,
        initialWord: word,
        passwordError: passwordError,
      ),
    );
    if (answer == null || !context.mounted) return;
    try {
      await _whileBusy(
        context,
        title: l10n.deleteAccountInProgress,
        work: () => controller.deleteAccount(answer.password),
        rethrowErrors: true,
      );
      return;
    } catch (error) {
      if (!context.mounted) return;
      if (error is AuthException && error.code == AppErrorCode.incorrectPassword) {
        word = answer.word;
        passwordError = appErrorMessage(context, error);
        continue;
      }
      showCategorySnackBar(
        context,
        error is AppException
            ? l10n.deleteAccountFailedReason(appErrorMessage(context, error))
            : l10n.deleteAccountFailed,
      );
      return;
    }
  }
}

/// Asks (the user types the confirmation word, since this can't be undone
/// and reaches every device), then erases every financial record and creates
/// the default categories again, behind a progress dialog. The deletes are
/// uploaded in the background like any other change.
Future<void> confirmResetData(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<_Confirmation>(
    context: context,
    builder: (context) => _TypeToConfirmDialog(
      title: l10n.resetDataTitle,
      body: l10n.resetDataBody,
      warning: l10n.resetDataWarning,
      word: l10n.resetDataConfirmWord,
      confirmLabel: l10n.resetDataConfirm,
    ),
  );
  if (confirmed == null || !context.mounted) return;

  final reset = ref.read(resetAppDataProvider);
  try {
    await _whileBusy(
      context,
      title: l10n.resetDataInProgress,
      work: () => reset((category) => category.l10nName(l10n)),
      rethrowErrors: true,
    );
    requestAutomationRun(ref);
    if (context.mounted) showCategorySnackBar(context, l10n.resetDataDone);
  } catch (_) {
    if (context.mounted) showCategorySnackBar(context, l10n.resetDataFailed);
  }
}

/// What the user typed in a [_TypeToConfirmDialog].
typedef _Confirmation = ({String word, String password});

/// Explains what is erased, and enables [confirmLabel] only once [word] is
/// typed (Reset data) and, with [askPassword], a password too (Delete
/// account). Pops a [_Confirmation], or null when cancelled.
class _TypeToConfirmDialog extends StatefulWidget {
  const _TypeToConfirmDialog({
    required this.title,
    required this.body,
    required this.warning,
    required this.word,
    required this.confirmLabel,
    this.askPassword = false,
    this.initialWord = '',
    this.passwordError,
  });

  final String title;
  final String body;
  final String warning;
  final String word;
  final String confirmLabel;
  final bool askPassword;

  /// The word typed last time, when the dialog is shown again.
  final String initialWord;

  /// Shown under the password field (the last try was wrong).
  final String? passwordError;

  @override
  State<_TypeToConfirmDialog> createState() => _TypeToConfirmDialogState();
}

class _TypeToConfirmDialogState extends State<_TypeToConfirmDialog> {
  late final _word = TextEditingController(text: widget.initialWord);
  final _password = TextEditingController();

  @override
  void dispose() {
    _word.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready =
        _word.text.trim().toUpperCase() == widget.word.toUpperCase() &&
        (!widget.askPassword || _password.text.isNotEmpty);
    return CategoryDialog(
      title: widget.title,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.body, style: context.textStyles.bodyMedium!.copyWith(color: context.muted)),
            const SizedBox(height: 16.0),
            Text(
              widget.warning,
              style: context.textStyles.bodyMedium!.copyWith(color: context.colors.error, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16.0),
            AppTextField(
              controller: _word,
              label: l10n.resetDataTypeToConfirm(widget.word),
              leadingIcon: Symbols.warning_rounded,
              textCapitalization: TextCapitalization.characters,
              autofocus: widget.initialWord.isEmpty,
              onChanged: (_) => setState(() {}),
            ),
            if (widget.askPassword) ...[
              const SizedBox(height: 16.0),
              AppTextField(
                controller: _password,
                label: l10n.passwordLabel,
                leadingIcon: Symbols.lock_rounded,
                isPassword: true,
                autofillHints: const [AutofillHints.password],
                autofocus: widget.initialWord.isNotEmpty,
                onChanged: (_) => setState(() {}),
              ),
              if (widget.passwordError case final error?) ...[
                const SizedBox(height: 4.0),
                Text(error, style: context.textStyles.bodySmall!.copyWith(color: context.colors.error)),
              ],
            ],
          ],
        ),
      ),
      actions: [
        CategoryDialogAction(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        TextButton(
          onPressed: ready ? () => Navigator.of(context).pop((word: _word.text, password: _password.text)) : null,
          style: TextButton.styleFrom(
            foregroundColor: context.colors.error,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
            textStyle: context.textButtonStyle,
          ),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Runs [work] behind a progress dialog that can't be dismissed and closes
/// itself when the work ends. Returns its result, or null when it failed
/// (unless [rethrowErrors]).
Future<T?> _whileBusy<T>(
  BuildContext context, {
  required String title,
  required Future<T> Function() work,
  bool rethrowErrors = false,
}) async {
  final running = work();
  // The dialog may be gone first: the router leaves the app on log out.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _BusyDialog(title: title, work: running),
    ),
  );
  try {
    return await running;
  } catch (_) {
    if (rethrowErrors) rethrow;
    return null;
  }
}

class _BusyDialog extends StatefulWidget {
  const _BusyDialog({required this.title, required this.work});

  final String title;
  final Future<Object?> work;

  @override
  State<_BusyDialog> createState() => _BusyDialogState();
}

class _BusyDialogState extends State<_BusyDialog> {
  @override
  void initState() {
    super.initState();
    widget.work.then<void>((_) {}, onError: (Object _) {}).whenComplete(() {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isActive) Navigator.of(context).removeRoute(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: CategoryDialog(
        title: widget.title,
        content: Row(
          children: [
            const SizedBox.square(dimension: 24.0, child: CircularProgressIndicator(strokeWidth: 3.0)),
            const SizedBox(width: 16.0),
            Expanded(
              child: Text(
                context.l10n.waitAMomentHint,
                style: context.textStyles.bodyMedium!.copyWith(color: context.muted),
              ),
            ),
          ],
        ),
        actions: const [],
      ),
    );
  }
}
