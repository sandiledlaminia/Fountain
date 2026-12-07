import 'dart:math' as math;
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../models.dart';
import '../top_bar.dart';
import '../widgets.dart';
import 'meetings_screen.dart';
import 'profile_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  static const _tabs = ['Recents', 'Following', 'Events'];
  static const _tabsHeight = 48.0;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final live = state.liveNow;
    final posts = _tab == 1
        ? state.posts
              .where((p) => state.following.contains(p.authorId))
              .toList()
        : state.posts;
    final events = state.meetings.where((m) => !m.isPast).toList();
    final pillsHeight = math.max(
      48.0,
      MediaQuery.textScalerOf(context).scale(14) * 1.5 + 12,
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: FountainAppBar(
        title: 'Fountain',
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(
            _tabsHeight + (live.isEmpty ? 0 : pillsHeight + 12),
          ),
          child: ContentWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: _tabsHeight,
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(left: 12),
                          child: Row(
                            children: [
                              for (var i = 0; i < _tabs.length; i++)
                                _FeedTab(
                                  _tabs[i],
                                  selected: _tab == i,
                                  onTap: () => setState(() => _tab = i),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (live.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = live.length == 1
                            ? constraints.maxWidth
                            : math.min(360.0, constraints.maxWidth * 0.88);
                        return SizedBox(
                          height: pillsHeight,
                          child: ListView.separated(
                            key: const ValueKey('live-carousel'),
                            scrollDirection: Axis.horizontal,
                            itemCount: live.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, i) => SizedBox(
                              width: width,
                              child: _LiveBanner(meeting: live[i]),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: ContentWidth(
        child: Builder(
          builder: (context) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeIn,
            child: ListView(
              key: ValueKey(_tab),
              padding: EdgeInsets.fromLTRB(
                12,
                MediaQuery.paddingOf(context).top + 4,
                12,
                120,
              ),
              children: [
                if (_tab == 2) ...[
                  if (events.isEmpty) const _EmptyFeed('No upcoming events.'),
                  for (final m in events) _EventTile(meeting: m),
                ] else ...[
                  if (posts.isEmpty)
                    const _EmptyFeed(
                      'Follow people from their profile to see their posts here.',
                    ),
                  for (final p in posts) PostCard(post: p),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedTab extends StatelessWidget {
  const _FeedTab(this.label, {required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Center(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.surfaceContainerHigh
                  : scheme.surfaceContainerHigh.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(24),
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontWeight: FontWeight.w800,
                color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(40),
    child: Center(child: Text(message, textAlign: TextAlign.center)),
  );
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final l10n = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: ListTile(
          leading: Icon(Iconsax.calendar_1, color: scheme.primary),
          title: Text(meeting.title),
          subtitle: Text(
            '${meeting.host} · ${l10n.formatMediumDate(meeting.start)}, '
            '${l10n.formatTimeOfDay(TimeOfDay.fromDateTime(meeting.start))}',
          ),
        ),
      ),
    );
  }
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

class PostCard extends StatefulWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final _boundary = GlobalKey();

  Post get post => widget.post;

  Future<void> _onMenu(String action) async {
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: post.body));
        messenger.showSnackBar(const SnackBar(content: Text('Copied')));
      case 'report':
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Report this post?'),
            content: const Text('Our team will review it.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Report'),
              ),
            ],
          ),
        );
        if (ok == true) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Thanks, we will review this post')),
          );
        }
      case 'snapshot':
        try {
          final boundary =
              _boundary.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3);
          final data = await image.toByteData(format: ImageByteFormat.png);
          await SharePlus.instance.share(
            ShareParams(
              files: [
                XFile.fromData(
                  data!.buffer.asUint8List(),
                  mimeType: 'image/png',
                  name: 'fountain-post.png',
                ),
              ],
              fileNameOverrides: ['fountain-post.png'],
            ),
          );
        } catch (_) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Could not create the image')),
          );
        }
    }
  }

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
    const pill = BoxDecoration();
    final live = state.liveNow.any((m) => m.hostId == post.authorId);
    final avatar = live
        ? Container(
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
              child: Avatar(post.author, radius: 18),
            ),
          )
        : Avatar(post.author, radius: 20);
    final meta = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: scheme.onSurfaceVariant);
    void openProfile() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(
          userId: post.authorId,
          name: post.author,
          church: post.church,
        ),
      ),
    );
    return RepaintBoundary(
      key: _boundary,
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    key: const ValueKey('post-avatar'),
                    onTap: openProfile,
                    child: avatar,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: openProfile,
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: post.author,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' · ${timeAgo(post.time)}',
                                        style: meta,
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 28,
                              height: 24,
                              child: PopupMenuButton<String>(
                                key: const ValueKey('post-menu'),
                                padding: EdgeInsets.zero,
                                iconSize: 18,
                                tooltip: 'More',
                                icon: Icon(
                                  Icons.more_vert,
                                  color: scheme.onSurfaceVariant,
                                ),
                                onSelected: _onMenu,
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'copy',
                                    child: Text('Copy text'),
                                  ),
                                  PopupMenuItem(
                                    value: 'snapshot',
                                    child: Text('Download image'),
                                  ),
                                  PopupMenuItem(
                                    value: 'report',
                                    child: Text('Report'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          post.body,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(height: 1.35),
                        ),
                        if (post.imageUrl != null) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: DecoratedBox(
                              position: DecorationPosition.foreground,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              child: AspectRatio(
                                aspectRatio: 16 / 10,
                                child: Image.network(
                                  post.imageUrl!,
                                  key: const ValueKey('post-image'),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  cacheWidth: 900,
                                  loadingBuilder: (_, child, progress) =>
                                      progress == null
                                      ? child
                                      : ColoredBox(
                                          color: scheme.surfaceContainerHigh,
                                        ),
                                  errorBuilder: (_, _, _) => ColoredBox(
                                    color: scheme.surfaceContainerHigh,
                                    child: Icon(
                                      LucideIcons.image,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        _actions(context, state, scheme, pill, mine, saved),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Divider(height: 1, color: scheme.outlineVariant),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(
    BuildContext context,
    AppState state,
    ColorScheme scheme,
    BoxDecoration pill,
    Reaction? mine,
    bool saved,
  ) {
    return Row(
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
          onTap: () =>
              state.addPost('Reposted from ${post.author}:\n${post.body}'),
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
