import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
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

/// Asks, then deletes the account on the server and erases this device's
/// data. The first request to a sleeping server can take a minute, so a
/// progress dialog stays up meanwhile.
Future<void> confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => CategoryDialog(
      title: l10n.deleteAccountTitle,
      message: l10n.deleteAccountBody,
      actions: [
        CategoryDialogAction(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        CategoryDialogAction(
          label: l10n.commonDelete,
          isDestructive: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  // Read now: the screen (and its ref) is gone once the router leaves the app.
  final controller = ref.read(authControllerProvider.notifier);
  try {
    await _whileBusy(context, title: l10n.deleteAccountInProgress, work: controller.deleteAccount, rethrowErrors: true);
  } catch (error) {
    if (!context.mounted) return;
    showCategorySnackBar(
      context,
      error is AppException
          ? l10n.deleteAccountFailedReason(appErrorMessage(context, error))
          : l10n.deleteAccountFailed,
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
                context.l10n.serverWakeUpHint,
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
