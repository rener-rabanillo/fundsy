/// Where the Fundsy server lives and how long the app waits for it.
abstract final class ApiConstants {
  /// The versioned API root. Set it per build with
  /// `--dart-define=API_BASE_URL=https://api.example.com/api/v1`. The default
  /// is a development server on the host machine as the Android emulator sees
  /// it (`10.0.2.2` is the host's loopback).
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000/api/v1');

  /// Identifies the app to the server, which shows it as the device name in
  /// the Security screen's sessions and access logs.
  static const String userAgentProduct = 'Fundsy/1.0.0';

  // The server runs on Render's free plan, which puts it to sleep when idle.
  // The first request after a nap waits until it has booted (about a minute,
  // sometimes more), so every wait is long enough to sit that out.
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration sendTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 120);
}
