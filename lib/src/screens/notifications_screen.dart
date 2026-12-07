import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static IconData _icon(NotificationKind k) => switch (k) {
        NotificationKind.like => Iconsax.heart,
        NotificationKind.comment => Iconsax.message,
        NotificationKind.prayer => Iconsax.heart_tick,
        NotificationKind.live => Iconsax.video,
        NotificationKind.reminder => Iconsax.calendar,
      };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.notifications;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (state.unreadCount > 0)
            TextButton(
              onPressed: state.markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: ContentWidth(
        child: items.isEmpty
            ? const Center(child: Text('You are all caught up.'))
            : ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final n = items[i];
                  return Card(
                    color: n.unread ? scheme.primaryContainer : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: scheme.surfaceContainerHighest,
                        child: Icon(_icon(n.kind), color: scheme.primary),
                      ),
                      title: Text(
                        n.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(n.body),
                      trailing: Text(
                        timeAgo(n.time),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
