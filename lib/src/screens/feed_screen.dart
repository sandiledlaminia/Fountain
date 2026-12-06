import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_state.dart';
import '../models.dart';
import '../top_bar.dart';
import '../widgets.dart';
import 'meetings_screen.dart';

const _liveGradients = [
  [Color(0xFF1B4F8A), Color(0xFF3A8DDE)],
  [Color(0xFF4A2C8A), Color(0xFF8B6CE0)],
  [Color(0xFF0B6B5E), Color(0xFF2FB59E)],
];

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final live = state.liveNow;
    final posts = state.posts;
    return Scaffold(
      appBar: const FountainAppBar(title: 'Fountain'),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        icon: const Icon(Iconsax.edit_2),
        label: const Text('Share'),
        onPressed: () async {
          final text = await askForText(
            context,
            title: 'Share with the community',
            hint: 'Encouragement, testimony, event…',
            action: 'Post',
          );
          if (text != null) state.addPost(text);
        },
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 120),
          children: [
            if (live.isNotEmpty) ...[
              const _SectionTitle('Live now'),
              SizedBox(
                height: 180,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: live.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => _LiveCard(
                    meeting: live[i],
                    colors: _liveGradients[i % _liveGradients.length],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            const _VerseCard(),
            const SizedBox(height: 16),
            const _SectionTitle('Community'),
            for (final p in posts) ...[
              _PostCard(post: p),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      );
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.meeting, required this.colors});

  final Meeting meeting;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    return Container(
      width: 270,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5484D),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '● LIVE',
                  style: TextStyle(
                    color: white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Iconsax.eye, size: 16, color: white),
              const SizedBox(width: 4),
              Text(
                compact(meeting.viewers),
                style: const TextStyle(color: white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Spacer(),
          Text(
            meeting.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            meeting.host,
            style: TextStyle(color: white.withValues(alpha: 0.85), fontSize: 12),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () => openMeetingLink(context, meeting.link),
              icon: const Icon(Iconsax.video, size: 18),
              label: const Text('Watch'),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  const _VerseCard();

  @override
  Widget build(BuildContext context) {
    final verse = AppScope.of(context).verseOfTheDay;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Iconsax.book_1, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Text('Word for today', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '“${verse.text}”',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: scheme.onPrimaryContainer,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            '${verse.reference} — ${verse.reflection}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final liked = state.isLiked(post);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Avatar(post.author),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${post.region} · ${timeAgo(post.time)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.body,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => state.toggleLike(post),
                  style: TextButton.styleFrom(
                    foregroundColor: liked ? const Color(0xFFE5484D) : null,
                  ),
                  icon: Icon(liked ? Icons.favorite : Iconsax.heart, size: 20),
                  label: Text(compact(post.likedBy.length)),
                ),
                TextButton.icon(
                  onPressed: () => _openComments(context),
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.onSurfaceVariant,
                  ),
                  icon: const Icon(Iconsax.message, size: 20),
                  label: Text(compact(post.comments.length)),
                ),
              ],
            ),
          ],
        ),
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
