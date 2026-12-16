import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/security/domain/entities/access_log_entry.dart';
import 'package:fundsy/features/security/domain/entities/active_session.dart';
import 'package:fundsy/features/security/domain/usecases/security_usecases.dart';
import 'package:fundsy/features/security/presentation/providers/biometric_lock_providers.dart';
import 'package:fundsy/features/security/presentation/providers/security_providers.dart';
import 'package:fundsy/features/security/presentation/widgets/change_password_sheet.dart';
import 'package:fundsy/features/security/presentation/widgets/confirm_password_dialog.dart';
import 'package:fundsy/features/security/presentation/widgets/security_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/security`: password, authentication (two-factor and the biometric app
/// lock), recent access logs and active sessions. Everything but the
/// biometric lock lives on the server, so those actions are disabled while
/// offline.
class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  static const int _recentLogs = 5;

  Future<void> _run(BuildContext context, Future<void> Function() action, {String? done}) async {
    try {
      await action();
      if (done != null && context.mounted) showCategorySnackBar(context, done);
    } catch (error) {
      if (context.mounted) showCategorySnackBar(context, securityErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final connection = ref.watch(connectionMonitorProvider);
    final twoFactor = ref.watch(twoFactorEnabledProvider);
    final logs = ref.watch(accessLogsProvider(_recentLogs));
    final sessions = ref.watch(activeSessionsProvider);

    final offline = connection == ConnectionStatus.offline;
    final unavailable = twoFactor.error is ServiceUnavailableException;
    final canAct = connection == ConnectionStatus.online && twoFactor.hasValue;
    final repository = ref.read(securityRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.drawerSecurity)),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(connectionMonitorProvider.notifier).check();
            ref
              ..invalidate(twoFactorEnabledProvider)
              ..invalidate(accessLogsProvider)
              ..invalidate(activeSessionsProvider);
          },
          child: ListView(
            padding: AppSpacing.pagePadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: spaced([
              if (offline)
                SecurityNotice(icon: Symbols.wifi_off_rounded, message: l10n.errorNoInternet)
              else if (unavailable)
                SecurityNotice(icon: Symbols.cloud_off_rounded, message: l10n.errorServerUnavailable),
              AppSection(
                title: l10n.securityPassword,
                children: [
                  ListItemCard(
                    leading: const TintedIcon(icon: Symbols.password_rounded),
                    title: l10n.changePassword,
                    label: l10n.changePasswordDescription,
                    dimmed: !canAct,
                    trailing: Icon(Symbols.chevron_right_rounded, color: context.muted),
                    onTap: canAct
                        ? () async {
                            if (await showChangePasswordSheet(context) && context.mounted) {
                              showCategorySnackBar(context, l10n.passwordChanged);
                            }
                          }
                        : null,
                  ),
                ],
              ),
              AppSection(
                title: l10n.securityAuthentication,
                children: [
                  SwitchField(
                    title: l10n.twoFactorTitle,
                    description: l10n.twoFactorDescription,
                    value: twoFactor.value ?? false,
                    onChanged: canAct
                        ? (on) async {
                            final password = await showConfirmPasswordDialog(
                              context,
                              title: l10n.twoFactorTitle,
                              message: l10n.twoFactorPasswordPrompt,
                            );
                            if (password == null || !context.mounted) return;
                            await _run(context, () async {
                              await SetTwoFactorEnabled(repository)(on, currentPassword: password);
                              ref.invalidate(twoFactorEnabledProvider);
                            });
                          }
                        : null,
                  ),
                  // On this device only, so it works offline.
                  SwitchField(
                    title: l10n.biometricTitle,
                    description: l10n.biometricDescription,
                    value: ref.watch(biometricLockProvider),
                    onChanged: (on) => _run(
                      context,
                      () => ref
                          .read(biometricLockProvider.notifier)
                          .set(on, reason: on ? l10n.biometricEnableReason : l10n.biometricDisableReason),
                    ),
                  ),
                ],
              ),
              AppSection(
                title: l10n.accessLogs,
                trailing: canAct
                    ? AppTextButton(
                        icon: Symbols.table_rows_rounded,
                        label: l10n.commonSeeMore,
                        onPressed: () => context.pushNamed('access-logs'),
                      )
                    : null,
                children: switch (logs) {
                  AsyncData(value: final entries) when entries.isEmpty => [SecurityListMessage(l10n.accessLogsEmpty)],
                  AsyncData(value: final entries) => [for (final entry in entries) _AccessLogCard(entry)],
                  AsyncError(:final error) => [SecurityListMessage(securityErrorMessage(context, error))],
                  _ => const [LinearProgressIndicator()],
                },
              ),
              AppSection(
                title: l10n.activeSessions,
                children: switch (sessions) {
                  AsyncData(value: final list) when list.isEmpty => [SecurityListMessage(l10n.sessionsEmpty)],
                  AsyncData(value: final list) => [
                    for (final session in list)
                      _SessionCard(
                        session,
                        onLogOut: canAct && !session.isCurrent
                            ? () async {
                                if (!await _confirmSessionLogOut(context, session) || !context.mounted) return;
                                await _run(context, () async {
                                  await LogOutSession(repository)(session);
                                  ref.invalidate(activeSessionsProvider);
                                }, done: l10n.sessionLoggedOut);
                              }
                            : null,
                      ),
                  ],
                  AsyncError(:final error) => [SecurityListMessage(securityErrorMessage(context, error))],
                  _ => const [LinearProgressIndicator()],
                },
              ),
            ], AppSpacing.section),
          ),
        ),
      ),
    );
  }

  static Future<bool> _confirmSessionLogOut(BuildContext context, ActiveSession session) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CategoryDialog(
        title: l10n.sessionLogOutTitle(deviceLabel(context, session.device)),
        message: l10n.sessionLogOutBody,
        actions: [
          CategoryDialogAction(label: l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
          CategoryDialogAction(
            label: l10n.logOut,
            isDestructive: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}

class _AccessLogCard extends StatelessWidget {
  const _AccessLogCard(this.entry);

  final AccessLogEntry entry;

  @override
  Widget build(BuildContext context) {
    return ListItemCard(
      leading: TintedIcon(icon: entry.action.icon),
      title: entry.action.label(context),
      label: deviceLabel(context, entry.device),
      trailing: ListItemTrailing(
        top: Text(
          entry.status.label(context),
          style: context.cardTitleStyle.copyWith(color: entry.status.color(context)),
        ),
        bottom: CardLabel(formatSecurityTime(entry.occurredAt)),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard(this.session, {required this.onLogOut});

  final ActiveSession session;
  final VoidCallback? onLogOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = [
      if (session.isCurrent)
        l10n.sessionThisDevice
      else
        l10n.sessionLastActive(formatSecurityTime(session.lastActiveAt)),
      ?session.location,
    ].join(' · ');
    return ListItemCard(
      leading: TintedIcon(icon: session.isCurrent ? Symbols.smartphone_rounded : Symbols.devices_rounded),
      title: deviceLabel(context, session.device),
      label: details,
      trailing: session.isCurrent
          ? null
          : IconButton(
              tooltip: l10n.logOut,
              onPressed: onLogOut,
              icon: Icon(Symbols.logout_rounded, color: onLogOut == null ? context.muted : context.colors.error),
            ),
    );
  }
}
