import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_state.dart';
import '../models.dart';
import '../top_bar.dart';
import '../widgets.dart';
import 'meetings_screen.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final live = state.liveNow;
    final posts = state.posts;
    return Scaffold(
      appBar: const FountainAppBar(title: 'Fountain'),
      floatingActionButton: _CreateMenu(isActive: isActive),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 120),
          children: [
            const _VerseCard(),
            const SizedBox(height: 12),
            if (live.isNotEmpty) ...[
              const _SectionTitle('Live now'),
              LayoutBuilder(
                builder: (context, constraints) {
                  final height = math.max(
                    48.0,
                    MediaQuery.textScalerOf(context).scale(14) * 1.5 + 12,
                  );
                  final width = live.length == 1
                      ? constraints.maxWidth
                      : math.min(360.0, constraints.maxWidth * 0.88);
                  return SizedBox(
                    height: height,
                    child: ListView.separated(
                      key: const ValueKey('live-carousel'),
                      scrollDirection: Axis.horizontal,
                      itemCount: live.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => SizedBox(
                        width: width,
                        child: _LiveBanner(meeting: live[i]),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
            const _SectionTitle('Community'),
            for (final p in posts) _PostCard(post: p),
          ],
        ),
      ),
    );
  }
}

class _CreateMenu extends StatefulWidget {
  const _CreateMenu({required this.isActive});

  final bool isActive;

  @override
  State<_CreateMenu> createState() => _CreateMenuState();
}

class _CreateMenuState extends State<_CreateMenu> {
  bool _expanded = false;

  @override
  void didUpdateWidget(covariant _CreateMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive) _expanded = false;
  }

  Future<void> _sharePost() async {
    setState(() => _expanded = false);
    final state = AppScope.of(context);
    final text = await askForText(
      context,
      title: 'Share with the community',
      hint: 'Encouragement, testimony, event…',
      action: 'Post',
    );
    if (text != null) state.addPost(text);
  }

  void _comingSoon(String feature) {
    setState(() => _expanded = false);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(feature),
        content: const Text('This feature is coming soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.bottomRight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_expanded) ...[
            _CreateAction(
              label: 'Announce an event',
              icon: Iconsax.calendar_add,
              onPressed: () => _comingSoon('Event announcements'),
            ),
            _CreateAction(
              label: 'Share a post',
              icon: Iconsax.edit_2,
              onPressed: _sharePost,
            ),
            _CreateAction(
              label: 'Start a live meeting',
              icon: Iconsax.video_add,
              onPressed: () => _comingSoon('Live meetings'),
            ),
          ],
          SizedBox(
            width: 48,
            height: 48,
            child: FloatingActionButton(
              heroTag: null,
              shape: const CircleBorder(),
              tooltip: _expanded ? 'Close create menu' : 'Create',
              onPressed: () => setState(() => _expanded = !_expanded),
              child: AnimatedRotation(
                turns: _expanded ? 0.125 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.add),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateAction extends StatelessWidget {
  const _CreateAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: scheme.onSurface,
              backgroundColor: scheme.surfaceContainerHigh,
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: Text(label),
          ),
          const SizedBox(width: 8),
          FloatingActionButton.small(
            heroTag: null,
            tooltip: label,
            onPressed: onPressed,
            child: Icon(icon),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class _LiveBanner extends StatelessWidget {
  const _LiveBanner({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    const liveRed = Color(0xFFFF3347);
    final audience = meeting.viewers > 0
        ? '${compact(meeting.viewers)} · '
        : '';
    void join() => openMeetingLink(context, meeting.link);

    return Semantics(
      button: true,
      label:
          'Join live: ${meeting.title}, hosted by ${meeting.host}'
          '${meeting.viewers > 0 ? ', ${meeting.viewers} watching' : ''}',
      onTap: join,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(32),
          child: InkWell(
            onTap: join,
            borderRadius: BorderRadius.circular(32),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      liveRed.withValues(alpha: 0.28),
                      liveRed.withValues(alpha: 0.10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: liveRed.withValues(alpha: 0.45)),
                  boxShadow: [
                    BoxShadow(
                      color: liveRed.withValues(alpha: 0.18),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 3, 12, 3),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: liveRed, width: 2),
                        ),
                        child: Avatar(meeting.host, radius: 14),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$audience${meeting.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'LIVE',
                        style: TextStyle(
                          color: liveRed,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.circle, size: 8, color: liveRed),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  const _VerseCard();

  String _greeting(DateTime now) => now.hour < 12
      ? 'Good morning'
      : now.hour < 17
      ? 'Good afternoon'
      : 'Good evening';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final verse = state.verseOfTheDay;
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final first = state.user?.name.trim().split(RegExp(r'\s+')).first ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            first.isEmpty
                ? '${_greeting(DateTime.now())} 👋'
                : '${_greeting(DateTime.now())}, $first 👋',
            style: theme.headlineSmall,
          ),
          const SizedBox(height: 2),
          Text(
            'Here is your word for today',
            style: theme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              text: '“${verse.text}” ',
              children: [
                TextSpan(
                  text: verse.reference,
                  style: TextStyle(
                    fontStyle: FontStyle.normal,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            style: theme.titleMedium?.copyWith(
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReactionDot extends StatelessWidget {
  const _ReactionDot({
    required this.reaction,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final Reaction reaction;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  static const _colors = {
    Reaction.green: Color(0xFF00E676),
    Reaction.orange: Color(0xFFFF9100),
    Reaction.red: Color(0xFFFF1744),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _colors[reaction]!;
    final name = reaction.name;
    return Semantics(
      button: true,
      selected: selected,
      label: '${name[0].toUpperCase()}${name.substring(1)} reaction',
      child: InkWell(
        key: ValueKey('react-$name'),
        borderRadius: BorderRadius.circular(40),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: selected ? color : color.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.onSurface : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 5),
                  Text(
                    compact(count),
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.decoration,
    required this.onTap,
    required this.child,
    this.tooltip,
  });

  final BoxDecoration decoration;
  final VoidCallback onTap;
  final Widget child;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = DecoratedBox(
      decoration: decoration,
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(widthFactor: 1, child: child),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});

  final Post post;

  Future<void> _react(BuildContext context, Reaction reaction) async {
    final state = AppScope.of(context);
    String? reason;
    if (reaction == Reaction.red && state.reactionOf(post) != Reaction.red) {
      reason = await askForText(
        context,
        title: 'Why red?',
        hint: 'Your reason is posted publicly as a comment',
        action: 'Post reason',
      );
      // No public reason, no reaction.
      if (reason == null) return;
    }
    await state.react(post, reaction, reason: reason);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mine = state.reactionOf(post);
    final saved = state.isSaved(post);
    final pill = BoxDecoration(
      borderRadius: BorderRadius.circular(40),
      border: Border.all(color: scheme.outlineVariant),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (state.liveNow.any((m) => m.hostId == post.authorId))
                Container(
                  key: const ValueKey('live-ring'),
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF9D4EDD), Color(0xFFFF1744)],
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    child: Avatar(post.author, radius: 15),
                  ),
                )
              else
                Avatar(post.author, radius: 15),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.author,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      post.church.isEmpty
                          ? timeAgo(post.time)
                          : '${abbreviate(post.church)} · ${timeAgo(post.time)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            post.body,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: pill,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final r in Reaction.values)
                              _ReactionDot(
                                reaction: r,
                                count: post.count(r),
                                selected: mine == r,
                                onTap: () => _react(context, r),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _PillButton(
                        decoration: pill,
                        onTap: () => _openComments(context),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.messageCircle,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(compact(post.comments.length)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _PillButton(
                key: const ValueKey('repost-button'),
                decoration: pill,
                tooltip: 'Repost',
                onTap: () => state.addPost(
                  'Reposted from ${post.author}:\n${post.body}',
                ),
                child: Icon(
                  LucideIcons.repeat2,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              _PillButton(
                key: const ValueKey('save-button'),
                decoration: pill,
                tooltip: saved ? 'Remove from saved' : 'Save',
                onTap: () => state.toggleSaved(post),
                child: Icon(
                  LucideIcons.bookmark,
                  size: 18,
                  color: saved ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: scheme.outlineVariant),
        ],
      ),
    );
  }

  // The sheet outlives this widget's snapshot, so re-read the live post.
  Post _current(AppState state) =>
      state.posts.firstWhere((p) => p.id == post.id, orElse: () => post);

  void _openComments(BuildContext context) {
    final state = AppScope.of(context);
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (ctx) => ListenableBuilder(
        listenable: state,
        builder: (ctx, _) {
          final comments = _current(state).comments;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Comments', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 8),
                if (comments.isEmpty) const Text('Be the first to reply.'),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final c in comments)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Avatar(c.author, radius: 16),
                          title: Text(c.text),
                          subtitle: Text(c.author),
                          trailing: c.red
                              ? const Icon(
                                  Icons.circle,
                                  size: 12,
                                  color: Color(0xFFE5484D),
                                )
                              : null,
                        ),
                    ],
                  ),
                ),
                TextField(
                  controller: controller,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Write a reply…',
                    suffixIcon: IconButton(
                      icon: const Icon(Iconsax.send_2),
                      onPressed: () {
                        final t = controller.text.trim();
                        if (t.isEmpty) return;
                        state.addComment(post, t);
                        controller.clear();
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
