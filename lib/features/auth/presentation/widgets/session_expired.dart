import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Opens the "Log in again" form over the current screen; logging in comes
/// back here.
void openReauthentication(BuildContext context) => context.pushNamed('login');

/// Asks the user to log in again after the server refused their session.
/// "Not now" keeps them in the app with their local data, unsynced.
Future<void> showSessionExpiredPrompt(BuildContext context) async {
  final l10n = context.l10n;
  final logIn = await showDialog<bool>(
    context: context,
    builder: (context) => CategoryDialog(
      title: l10n.sessionExpiredTitle,
      message: l10n.sessionExpiredBody,
      actions: [
        CategoryDialogAction(label: l10n.sessionExpiredNotNow, onPressed: () => Navigator.of(context).pop(false)),
        CategoryDialogAction(label: l10n.logIn, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ),
  );
  if (logIn == true && context.mounted) openReauthentication(context);
}

/// A strip above an online-only feature (chat, risk analysis) that needs a
/// session: [message] says what logging in unlocks, with a Log in button.
class SessionExpiredBanner extends StatelessWidget {
  const SessionExpiredBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final foreground = context.colors.onErrorContainer;
    return Container(
      width: double.infinity,
      color: context.colors.errorContainer,
      padding: const EdgeInsets.fromLTRB(16.0, 4.0, 8.0, 4.0),
      child: Row(
        children: [
          Icon(Symbols.lock_clock_rounded, size: 20.0, color: foreground),
          const SizedBox(width: AppSpacing.cardIconGap),
          Expanded(
            child: Text(message, style: context.bodyText.copyWith(color: foreground)),
          ),
          TextButton(
            onPressed: () => openReauthentication(context),
            child: Text(context.l10n.logIn, style: context.textButtonStyle.copyWith(color: foreground)),
          ),
        ],
      ),
    );
  }
}
