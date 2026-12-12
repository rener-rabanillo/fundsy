import 'dart:io';

/// Settings for the integration tests, which run against a real fundsy-api.
///
/// - `FUNDSY_API_URL`: the API root, e.g. `http://127.0.0.1:3100/api/v1`.
/// - `FUNDSY_API_LOG`: the server's console log. The server prints emails
///   there when `SMTP_URL` is unset (development), which is how the tests
///   read the codes it sends.
///
/// Without both, the integration tests are skipped.
abstract final class ApiTestServer {
  static String? get baseUrl => Platform.environment['FUNDSY_API_URL'];

  static String? get logPath => Platform.environment['FUNDSY_API_LOG'];

  /// A reason to skip, or null when the server is configured.
  static String? get skipReason =>
      baseUrl == null || logPath == null ? 'Set FUNDSY_API_URL and FUNDSY_API_LOG to run the API tests.' : null;

  /// Optional: a Node script that clears the test database's rate-limit
  /// counters (`FUNDSY_API_RESET_SCRIPT`), so a full run doesn't hit the
  /// server's per-IP limits (e.g. 10 registrations an hour).
  static Future<void> resetRateLimits() async {
    final script = Platform.environment['FUNDSY_API_RESET_SCRIPT'];
    if (script == null) return;
    final result = await Process.run('node', [script]);
    if (result.exitCode != 0) throw StateError('Rate-limit reset failed: ${result.stderr}');
  }

  static int _counter = 0;

  /// A fresh address for each call, so runs never collide.
  static String uniqueEmail(String tag) =>
      'it-$tag-${DateTime.now().microsecondsSinceEpoch}-${_counter++}@example.test';

  static const Map<String, String> _subjects = {
    'verify_email': 'Verify your Fundsy email',
    'two_factor_authentication': 'Your Fundsy sign-in code',
    'password_reset': 'Reset your Fundsy password',
  };

  /// The latest code emailed to [email] for [purpose], waiting for it to
  /// appear in the log (emails are sent in the background).
  static Future<String> latestCode(String email, String purpose, {String? notEqual}) async {
    final subject = _subjects[purpose]!;
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (true) {
      final code = _findLatest(await File(logPath!).readAsString(), email, subject);
      if (code != null && code != notEqual) return code;
      if (DateTime.now().isAfter(deadline)) throw StateError('No $purpose code for $email in the server log.');
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  static String? _findLatest(String log, String email, String subject) {
    final lines = log.replaceAll('\r\n', '\n').split('\n');
    String? found;
    for (var index = 0; index + 1 < lines.length; index++) {
      if (lines[index] != 'To: $email' || lines[index + 1] != 'Subject: $subject') continue;
      for (var next = index + 2; next < lines.length && next < index + 10; next++) {
        if (RegExp(r'^\d{6}$').hasMatch(lines[next].trim())) {
          found = lines[next].trim();
          break;
        }
      }
    }
    return found;
  }
}
