import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the newest notification the user has seen in the list (the
/// count on the notifications button is everything newer). Device-local.
class NotificationSeenStore {
  NotificationSeenStore({SharedPreferencesAsync? preferences}) : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _key = 'notifications_seen_through_id';

  final SharedPreferencesAsync _preferences;

  Future<int> seenThroughId() async => await _preferences.getInt(_key) ?? 0;

  Future<void> setSeenThroughId(int id) => _preferences.setInt(_key, id);
}
