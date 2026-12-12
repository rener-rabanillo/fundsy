import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/features/notifications/presentation/providers/notification_providers.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The app bar's notifications action: opens `/notifications`, with the
/// number of notifications delivered since it was last tapped. Tapping clears
/// the number, whether or not the notifications get read.
class NotificationsButton extends ConsumerWidget {
  const NotificationsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unseenNotificationCountProvider).value ?? 0;
    return IconButton(
      tooltip: count == 0 ? context.l10n.notifications : context.l10n.notificationsNew('$count'),
      onPressed: () async {
        context.pushNamed('notifications');
        await ref.read(markNotificationsSeenProvider)();
        ref.invalidate(unseenNotificationCountProvider);
      },
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: const Icon(Symbols.notifications_none_rounded),
      ),
    );
  }
}
