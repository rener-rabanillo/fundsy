import 'package:material_ui/material_ui.dart' show Color;

/// A delivered reminder notification, kept in the device's inbox
/// (`notifications`, device-local, never synced).
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.payload,
    this.icon,
    this.color,
    required this.isRead,
    required this.deliveredAt,
  });

  final int id;
  final String title;
  final String body;

  /// The route opened when the notification is tapped; null for none.
  final String? payload;

  /// The `assets/icons` key of what it's about (account, goal or category),
  /// shown on [color]. Null with a [color]: a transfer (the transfer glyph).
  /// Both null: the daily reminder.
  final String? icon;
  final Color? color;

  /// Whether the user opened it from the notifications screen.
  final bool isRead;

  /// When it was delivered (local time).
  final DateTime deliveredAt;
}
