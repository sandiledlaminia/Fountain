import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_state.dart';
import '../widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    if (user == null) return const Scaffold();
    final mine = state.posts.where((p) => p.authorId == user.uid).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ContentWidth(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: Avatar(user.name, radius: 36)),
            const SizedBox(height: 12),
            Center(
              child: Text(
                user.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Center(
              child: Text(
                user.church.isEmpty
                    ? '$mine posts'
                    : '${user.church} · $mine posts',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Iconsax.edit),
                title: const Text('Edit profile'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _edit(context, state),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Iconsax.logout),
                title: const Text('Sign out'),
                onTap: () {
                  Navigator.of(context).pop();
                  state.signOut();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _edit(BuildContext context, AppState state) {
    final name = TextEditingController(text: state.user!.name);
    final church = TextEditingController(text: state.user!.church);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: church,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Church'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final n = name.text.trim();
              if (n.isNotEmpty) state.updateProfile(n, church.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
