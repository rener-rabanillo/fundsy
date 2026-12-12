import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/app.dart';
import 'package:fundsy/app/background/background_automation.dart';
import 'package:fundsy/app/background/notification_taps.dart';
import 'package:fundsy/core/network/api_client.dart';
import 'package:fundsy/core/network/token_store.dart';
import 'package:fundsy/core/providers/api_providers.dart';
import 'package:fundsy/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fundsy/features/auth/data/repositories/remote_auth_repository.dart';
import 'package:fundsy/features/auth/presentation/providers/auth_providers.dart';
import 'package:fundsy/features/preferences/data/datasources/preferences_local_datasource.dart';
import 'package:fundsy/features/preferences/presentation/providers/preferences_providers.dart';
import 'package:fundsy/features/reminders/data/notifications/flutter_notification_gateway.dart';
import 'package:fundsy/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:fundsy/features/security/data/datasources/biometric_lock_local_datasource.dart';
import 'package:fundsy/features/security/presentation/providers/biometric_lock_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read the session before the first frame so the router starts on the
  // right screen (onboarding or Home) without a flash.
  final tokenStore = const SecureTokenStore();
  final apiClient = ApiClient(tokenStore);
  final authRepository = RemoteAuthRepository(AuthRemoteDatasource(apiClient), tokenStore);
  // An expired session keeps the user in the app with their local data until
  // they log in again or log out.
  final sessionExpired = await authRepository.isSessionExpired();
  final isSignedIn = sessionExpired || await authRepository.isSignedIn();
  // The theme and language, so the first frame already uses them.
  final preferences = await PreferencesLocalDatasource().read();
  // The biometric lock, so a locked app never shows its data.
  final biometricLock = await BiometricLockLocalDatasource().isEnabled();

  // Reminder notifications: tapping one opens its route.
  FlutterNotificationGateway? notifications;
  String? launchRoute;
  try {
    notifications = await FlutterNotificationGateway.initialize(onTap: NotificationTaps.add);
    launchRoute = await notifications.launchPayload();
  } catch (_) {
    // Unsupported platform or plugin failure: the app works without reminders.
  }

  // Scheduled transactions, earned interest, reminders and sync keep running
  // every 6 hours while the app is closed.
  try {
    await BackgroundAutomation.register();
  } catch (_) {
    // Unsupported platform: the foreground controller still runs them.
  }

  runApp(
    ProviderScope(
      // No automatic retries: providers read the local database, so a failure
      // won't fix itself in a few seconds, and while Riverpod retries it reports
      // "loading" (endless spinners) instead of the error. Screens offer a Retry
      // button instead.
      retry: (retryCount, error) => null,
      overrides: [
        tokenStoreProvider.overrideWithValue(tokenStore),
        apiClientProvider.overrideWithValue(apiClient),
        authRepositoryProvider.overrideWithValue(authRepository),
        initialSignedInProvider.overrideWithValue(isSignedIn),
        initialSessionExpiredProvider.overrideWithValue(sessionExpired),
        initialPreferencesProvider.overrideWithValue(preferences),
        initialBiometricLockProvider.overrideWithValue(biometricLock),
        notificationGatewayProvider.overrideWithValue(notifications),
        launchNotificationRouteProvider.overrideWithValue(launchRoute),
      ],
      child: const Fundsy(),
    ),
  );
}
