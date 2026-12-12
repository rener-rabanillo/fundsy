import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Routes from tapped notifications (their payload, e.g. `/accounts/<id>`),
/// bridged from the plugin callback (set up before `runApp`) to the app.
abstract final class NotificationTaps {
  static final StreamController<String?> _taps = StreamController<String?>.broadcast();

  static Stream<String?> get stream => _taps.stream;

  static void add(String? payload) => _taps.add(payload);
}

/// The route of the notification that launched the app, if one did.
final launchNotificationRouteProvider = Provider<String?>((ref) => null);
