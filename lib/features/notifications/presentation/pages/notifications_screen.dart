import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/notifications/domain/entities/app_notification.dart';
import 'package:fundsy/features/notifications/presentation/providers/notification_providers.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/notifications`: every delivered reminder kept on this device, newest
/// first. Unread ones carry a dot; read ones a double check. Tapping one marks
/// it read and opens its route.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.notifications)),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          color: context.accent,
          onRefresh: () => ref.refresh(notificationsProvider.future),
          child: switch (notifications) {
            AsyncData(:final value) when value.isEmpty => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              children: [
                const SizedBox(height: 48.0),
                Icon(Symbols.notifications_none_rounded, size: 40.0, color: context.muted),
                const SizedBox(height: 8.0),
                Text(
                  context.l10n.noNotificationsYet,
                  textAlign: TextAlign.center,
                  style: context.bodyText.copyWith(color: context.muted),
                ),
              ],
            ),
            AsyncData(:final value) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              itemCount: value.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.listItem),
              itemBuilder: (context, index) => NotificationCard(notification: value[index]),
            ),
            AsyncError() => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: AppSpacing.pagePadding,
              children: [
                RetryMessage(
                  message: context.l10n.notificationsLoadFailed,
                  onRetry: () => ref.invalidate(notificationsProvider),
                ),
              ],
            ),
            _ => Center(child: CircularProgressIndicator(color: context.accent)),
          },
        ),
      ),
    );
  }
}

/// One notification: an icon for what it's about, the title, the full body,
/// when it was delivered, and whether it has been read.
class NotificationCard extends ConsumerWidget {
  const NotificationCard({super.key, required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final read = notification.isRead;
    return AppCard(
      onTap: () => _open(context, ref),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Opacity(
            opacity: read ? 0.6 : 1.0,
            child: NotificationIcon(notification: notification),
          ),
          const SizedBox(width: AppSpacing.cardIconGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardTitle(notification.title, color: read ? context.muted : null),
                Text(
                  notification.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.bodyText.copyWith(color: read ? context.muted : null),
                ),
                const SizedBox(height: 4.0),
                CardLabel(
                  formatNotificationTime(
                    notification.deliveredAt,
                    yesterday: (clock) => context.l10n.yesterdayAt(clock),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.cardIconGap),
          _ReadIndicator(read: read),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final payload = notification.payload;
    if (payload != null && payload.startsWith('/')) context.push(payload);
    if (notification.isRead) return;
    try {
      await ref.read(markNotificationReadProvider)(notification.id);
    } on StateError {
      // Expired and purged meanwhile: the list reloads without it.
    }
  }
}

/// The icon the notification was delivered with: the account's, goal's or
/// category's icon on its color, the transfer glyph for an uncategorized
/// transfer, or a note for the daily reminder.
class NotificationIcon extends StatelessWidget {
  const NotificationIcon({super.key, required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) => switch ((notification.icon, notification.color)) {
    (final String icon, final Color color) => CategoryIcon(icon: icon, color: color),
    (null, final Color color) => TintedIcon(icon: Symbols.swap_horiz_rounded, color: color),
    _ => const TintedIcon(icon: Symbols.edit_note_rounded),
  };
}

/// Unread: a dot in the accent color. Read: a muted double check.
class _ReadIndicator extends StatelessWidget {
  const _ReadIndicator({required this.read});

  final bool read;

  @override
  Widget build(BuildContext context) => Semantics(
    label: read ? context.l10n.read : context.l10n.unread,
    child: SizedBox(
      width: 16.0,
      height: 16.0,
      child: read
          ? Icon(Symbols.done_all_rounded, size: 16.0, color: context.muted)
          : Center(
              child: DecoratedBox(
                decoration: BoxDecoration(color: context.accentForeground, shape: BoxShape.circle),
                child: const SizedBox(width: 8.0, height: 8.0),
              ),
            ),
    ),
  );
}

/// "2:30 PM" today, "Yesterday · 2:30 PM", "Dec 8 · 2:30 PM", with the year
/// when it isn't this year.
String formatNotificationTime(DateTime time, {DateTime? now, String Function(String clock)? yesterday}) {
  final today = now ?? DateTime.now();
  final day = DateTime(time.year, time.month, time.day);
  final todayDate = DateTime(today.year, today.month, today.day);
  final clock = DateFormat.jm().format(time);
  if (day == todayDate) return clock;
  if (day == DateTime(today.year, today.month, today.day - 1)) return yesterday?.call(clock) ?? 'Yesterday · $clock';
  final date = (time.year == today.year ? DateFormat.MMMd() : DateFormat.yMMMd()).format(time);
  return '$date · $clock';
}
