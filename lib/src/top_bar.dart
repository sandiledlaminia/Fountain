import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'app_state.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets.dart';

/// App bar shared by the main tabs: title, notifications and profile.
class FountainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FountainAppBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final unread = state.unreadCount;
    return AppBar(
      title: Text(title),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text('$unread'),
            child: const Icon(Iconsax.notification),
          ),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 12),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
            child: Tooltip(
              message: 'Profile',
              child: Avatar(state.user?.name ?? '?', radius: 16),
            ),
          ),
        ),
      ],
    );
  }
}
