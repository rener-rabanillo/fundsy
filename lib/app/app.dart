import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/app/background/notification_taps.dart';
import 'package:fundsy/app/lock/app_lock_gate.dart';
import 'package:fundsy/app/themes/app_themes.dart';
import 'package:fundsy/app/routes/app_router.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/auth/presentation/widgets/session_expired.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/preferences/presentation/providers/preferences_providers.dart';
import 'package:fundsy/l10n/l10n.dart';

class Fundsy extends ConsumerStatefulWidget {
  const Fundsy({super.key});

  @override
  ConsumerState<Fundsy> createState() => _FundsyState();
}

class _FundsyState extends ConsumerState<Fundsy> {
  StreamSubscription<String?>? _taps;
  bool _promptingLogIn = false;

  @override
  void initState() {
    super.initState();
    // Checks the connection now and keeps it current while the app is open,
    // so nothing waits on a network probe.
    ref.read(connectionMonitorProvider);
    // Starts the foreground automations (launch run, 15-minute timer, resume).
    ref.read(automationControllerProvider);
    // A first-time user gets the default categories.
    ref.read(defaultCategoriesProvider);
    _taps = NotificationTaps.stream.listen(_open);
    final launchRoute = ref.read(launchNotificationRouteProvider);
    if (launchRoute != null) WidgetsBinding.instance.addPostFrameCallback((_) => _open(launchRoute));
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  /// Opens a notification's route. A null payload (the daily reminder) just
  /// brings the app forward.
  void _open(String? route) {
    // A reminder was delivered: a run moves it into the notifications inbox.
    ref.read(automationControllerProvider.notifier).trigger();
    if (route == null || !route.startsWith('/') || !ref.read(authControllerProvider)) return;
    ref.read(routerProvider).push(route);
  }

  /// Asks the user to log in again while the session is expired. Shown when
  /// the server refuses the session and each time the device comes back
  /// online; "Not now" keeps them in the app with their local data.
  Future<void> _promptLogIn() async {
    if (_promptingLogIn || !ref.read(authControllerProvider) || !ref.read(sessionExpiredProvider)) return;
    final router = ref.read(routerProvider);
    // Already on the "Log in again" form.
    if (const {'/login', '/verify'}.contains(router.state.matchedLocation)) return;
    final navigatorContext = router.routerDelegate.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    _promptingLogIn = true;
    try {
      await showSessionExpiredPrompt(navigatorContext);
    } finally {
      _promptingLogIn = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(sessionExpiredProvider, (previous, expired) {
      if (expired && previous != true) _promptLogIn();
    });
    ref.listen<ConnectionStatus>(connectionMonitorProvider, (previous, status) {
      if (status == ConnectionStatus.online && previous != ConnectionStatus.online) _promptLogIn();
    });
    final preferences = ref.watch(preferencesProvider);
    // Dates and numbers formatted with intl follow the chosen language.
    Intl.defaultLocale = preferences.language.code;
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: preferences.theme.themeMode,
      locale: Locale(preferences.language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      // material_ui's own delegates: its widgets read material_ui's
      // MaterialLocalizations, not flutter_localizations' ones.
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: ref.watch(routerProvider),
      // The biometric lock screen covers every route.
      builder: (context, child) => AppLockGate(child: child),
    );
  }
}
