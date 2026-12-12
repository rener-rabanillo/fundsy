import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/preferences/presentation/providers/preferences_providers.dart';
import 'package:fundsy/features/profile/presentation/providers/profile_providers.dart';
import 'package:fundsy/features/security/presentation/providers/biometric_lock_providers.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Asks, then logs out (the router then shows the onboarding screen). The
/// data stays on the device.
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
  if (confirmed != true) return;
  try {
    await ref.read(authControllerProvider.notifier).logOut();
  } catch (_) {
    if (context.mounted) showCategorySnackBar(context, l10n.logOutFailed);
  }
}

/// Asks, then deletes the account and erases this device's data.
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
  if (confirmed != true) return;
  try {
    await ref.read(authControllerProvider.notifier).deleteAccount();
    ref.invalidate(profileProvider);
    // The preferences were erased too: back to the defaults.
    await ref.read(preferencesProvider.notifier).reload();
    ref.read(biometricLockProvider.notifier).forget();
  } catch (_) {
    if (context.mounted) showCategorySnackBar(context, l10n.deleteAccountFailed);
  }
}
