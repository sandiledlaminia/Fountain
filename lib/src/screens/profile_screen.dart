import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_state.dart';
import '../widgets.dart';
import 'feed_screen.dart';
import 'settings_screen.dart';

/// X-style profile page. Without [userId] it shows the signed-in user's own
/// profile (with edit / sign out); otherwise it shows another author.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.userId, this.name, this.church = ''});

  final String? userId;
  final String? name;
  final String church;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.user;
    if (me == null) return const Scaffold();
    final isMe = widget.userId == null || widget.userId == me.uid;
    final uid = isMe ? me.uid : widget.userId!;
    final name = isMe ? me.name : (widget.name ?? '');
    final church = isMe ? me.church : widget.church;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final posts = state.posts.where((p) => p.authorId == uid).toList();
    final replies = [
      for (final p in state.posts)
        for (final c in p.comments)
          if (c.author == name) (post: p, comment: c),
    ];
    final reactions = posts.fold<int>(0, (n, p) => n + p.reactions.length);

    return Scaffold(
      body: ContentWidth(
        maxWidth: 640,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 130,
              title: Text(name),
              actions: [
                if (isMe)
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'signout') {
                        Navigator.of(context).pop();
                        state.signOut();
                      } else if (v == 'settings') {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'settings',
                        child: Row(
                          children: [
                            Icon(Iconsax.setting_2, size: 18),
                            SizedBox(width: 10),
                            Text('Settings'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'signout',
                        child: Row(
                          children: [
                            Icon(Iconsax.logout, size: 18),
                            SizedBox(width: 10),
                            Text('Sign out'),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primary.withValues(alpha: 0.85),
                        scheme.tertiary.withValues(alpha: 0.6),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Transform.translate(
                          offset: const Offset(0, -32),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Theme.of(context).scaffoldBackgroundColor,
                            ),
                            child: Avatar(name, radius: 40),
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: isMe
                              ? OutlinedButton(
                                  onPressed: () => _edit(context, state),
                                  child: const Text('Edit profile'),
                                )
                              : state.following.contains(uid)
                              ? OutlinedButton(
                                  onPressed: () => state.toggleFollow(uid),
                                  child: const Text('Following'),
                                )
                              : FilledButton(
                                  onPressed: () => state.toggleFollow(uid),
                                  child: const Text('Follow'),
                                ),
                        ),
                      ],
                    ),
                    Transform.translate(
                      offset: const Offset(0, -20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: text.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (church.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.church,
                                  size: 16,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    church,
                                    style: text.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _Stat(posts.length, 'Posts'),
                              const SizedBox(width: 16),
                              _Stat(reactions, 'Reactions'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Row(
                children: [
                  _TabLabel('Posts', _tab == 0, () => setState(() => _tab = 0)),
                  _TabLabel(
                    'Replies',
                    _tab == 1,
                    () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Divider(height: 1, color: scheme.outlineVariant),
            ),
            if (_tab == 0)
              if (posts.isEmpty)
                const SliverToBoxAdapter(child: _Empty('No posts yet.'))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 40),
                  sliver: SliverList.list(
                    children: [for (final p in posts) PostCard(post: p)],
                  ),
                )
            else if (replies.isEmpty)
              const SliverToBoxAdapter(child: _Empty('No replies yet.'))
            else
              SliverList.list(
                children: [
                  for (final r in replies)
                    ListTile(
                      title: Text(r.comment.text),
                      subtitle: Text('Replying to ${r.post.author}'),
                    ),
                ],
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

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: compact(value),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text: ' $label',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel(this.label, this.selected, this.onTap);

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 4,
                width: 56,
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(40),
    child: Center(child: Text(message)),
  );
}
