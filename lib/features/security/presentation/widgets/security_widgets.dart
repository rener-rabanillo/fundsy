import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Why a security call failed, in words the user can act on.
String securityErrorMessage(BuildContext context, Object error) => switch (error) {
  ServiceUnavailableException(offline: true) => context.l10n.errorNoInternet,
  ServiceUnavailableException() => context.l10n.errorServerUnavailable,
  AppException() => appErrorMessage(context, error),
  _ => context.l10n.commonSomethingWentWrong,
};

/// The device's name for display: "Fundsy · Android" for this app, the raw
/// User-Agent for anything else, or "Unknown device".
String deviceLabel(BuildContext context, String? device) {
  final value = device?.trim() ?? '';
  if (value.isEmpty) return context.l10n.unknownDevice;
  final app = RegExp(r'^Fundsy/\S+ \((.+)\)$').firstMatch(value);
  return app == null ? value : 'Fundsy · ${app.group(1)}';
}

/// "Dec 11, 2026, 9:41 AM" in local time.
String formatSecurityTime(DateTime time) => DateFormat.yMMMd().add_jm().format(time.toLocal());

extension AccessActionText on AccessAction {
  String label(BuildContext context) => switch (this) {
    AccessAction.logIn => context.l10n.accessActionLogIn,
    AccessAction.otpRequest => context.l10n.accessActionOtpRequest,
    AccessAction.logOut => context.l10n.accessActionLogOut,
    AccessAction.sync => context.l10n.accessActionSync,
  };

  IconData get icon => switch (this) {
    AccessAction.logIn => Symbols.login_rounded,
    AccessAction.otpRequest => Symbols.pin_rounded,
    AccessAction.logOut => Symbols.logout_rounded,
    AccessAction.sync => Symbols.cloud_sync_rounded,
  };
}

extension AccessStatusText on AccessStatus {
  String label(BuildContext context) => switch (this) {
    AccessStatus.success => context.l10n.accessStatusSuccess,
    AccessStatus.failed => context.l10n.accessStatusFailed,
  };

  Color color(BuildContext context) => switch (this) {
    AccessStatus.success => context.creditColor,
    AccessStatus.failed => context.debitColor,
  };
}

/// A muted card explaining why the security settings can't be used now.
class SecurityNotice extends StatelessWidget {
  const SecurityNotice({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.card),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintedIcon(icon: icon),
          const SizedBox(width: AppSpacing.cardIconGap),
          Expanded(
            child: Text(message, style: context.bodyText.copyWith(color: context.muted)),
          ),
        ],
      ),
    );
  }
}

/// Text in place of a list that couldn't load or is empty.
class SecurityListMessage extends StatelessWidget {
  const SecurityListMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Text(message, style: context.bodyText.copyWith(color: context.muted));
}
