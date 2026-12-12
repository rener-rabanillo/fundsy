import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/notifications/domain/entities/app_notification.dart';

/// A `notifications` row.
final class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
    required this.icon,
    required this.color,
    required this.status,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, Object?> map) => NotificationModel(
    id: map['id']! as int,
    title: map['title']! as String,
    body: map['body']! as String,
    payload: map['payload'] as String?,
    icon: map['icon'] as String?,
    color: map['color'] as int?,
    status: map['status']! as String,
    createdAt: map['created_at']! as String,
  );

  final int id;
  final String title;
  final String body;
  final String? payload;
  final String? icon;

  /// ARGB.
  final int? color;

  /// `delivered` or `read`.
  final String status;

  /// UTC, when the notification was delivered.
  final String createdAt;

  AppNotification toEntity() => AppNotification(
    id: id,
    title: title,
    body: body,
    payload: payload,
    icon: icon,
    color: color == null ? null : DbCodecs.decodeColor(color),
    isRead: status == 'read',
    deliveredAt: DateTime.parse(createdAt).toLocal(),
  );
}
