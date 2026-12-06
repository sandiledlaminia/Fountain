import 'dart:async';

import '../models.dart';
import 'backend.dart';

class _Feed<T> {
  _Feed(this.items);

  List<T> items;
  final _controller = StreamController<List<T>>.broadcast();

  Stream<List<T>> watch() async* {
    yield items;
    yield* _controller.stream;
  }

  void set(List<T> next) {
    items = next;
    _controller.add(next);
  }
}

/// In-memory backend for tests and previews; passwords of 6+ characters are accepted.
class MemoryBackend implements Backend {
  MemoryBackend({AppUser? signedInAs}) : _user = signedInAs;

  AppUser? _user;
  final _auth = StreamController<AppUser?>.broadcast();
  int _ids = 0;

  final _posts = _Feed<Post>([
    Post(
      id: 'p1',
      authorId: 'u-nomsa',
      author: 'Nomsa Dlamini',
      church: 'Cathedral of St Mary',
      body: 'Sivuke sibonga Nkulunkulu! What a blessed Sunday service.',
      time: DateTime.now().subtract(const Duration(hours: 2)),
      reactions: {'a': Reaction.green, 'b': Reaction.green},
      comments: [Comment('Thabo', 'Amen!')],
    ),
  ]);
  final _prayers = _Feed<PrayerRequest>([
    PrayerRequest(
      id: 'r1',
      authorId: 'u-x',
      author: 'Anonymous',
      body: 'Please pray for my mother who is recovering in hospital.',
      time: DateTime.now().subtract(const Duration(hours: 3)),
      prayedBy: ['a'],
    ),
  ]);
  final _meetings = _Feed<Meeting>([]);

  String _id() => 'm${_ids++}';

  void _setUser(AppUser? u) {
    _user = u;
    _auth.add(u);
  }

  @override
  Stream<AppUser?> authChanges() async* {
    yield _user;
    yield* _auth.stream;
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (password.length < 6) {
      throw BackendException('Incorrect email or password.');
    }
    _setUser(AppUser(
      uid: 'u-$email',
      name: email.split('@').first,
      church: '',
    ));
  }

  @override
  Future<void> signInWithGoogle() async => _setUser(
        const AppUser(uid: 'u-google', name: 'Google User', church: ''),
      );

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String church,
  }) async =>
      _setUser(AppUser(uid: 'u-$email', name: name, church: church));

  @override
  Future<void> signOut() async => _setUser(null);

  @override
  Future<void> updateProfile(AppUser user) async => _setUser(user);

  @override
  Stream<List<Post>> watchPosts() => _posts.watch();

  @override
  Future<void> addPost(AppUser user, String body) async => _posts.set([
        Post(
          id: _id(),
          authorId: user.uid,
          author: user.name,
          church: user.church,
          body: body,
          time: DateTime.now(),
        ),
        ..._posts.items,
      ]);

  List<String> _toggle(List<String> list, String uid, bool on) => on
      ? [...list.where((e) => e != uid), uid]
      : list.where((e) => e != uid).toList();

  Post _copyPost(
    Post x, {
    Map<String, Reaction>? reactions,
    List<String>? savedBy,
    List<Comment>? comments,
  }) =>
      x.copyWith(reactions: reactions, savedBy: savedBy, comments: comments);

  @override
  Future<void> setReaction(
    Post p,
    String uid,
    Reaction? reaction, {
    Comment? reason,
  }) async =>
      _posts.set([
        for (final x in _posts.items)
          x.id == p.id
              ? _copyPost(
                  x,
                  reactions: {
                    for (final e in x.reactions.entries)
                      if (e.key != uid) e.key: e.value,
                    if (reaction != null) uid: reaction,
                  },
                  comments: reason == null ? null : [...x.comments, reason],
                )
              : x,
      ]);

  @override
  Future<void> setSaved(Post p, String uid, bool saved) async => _posts.set([
        for (final x in _posts.items)
          x.id == p.id ? _copyPost(x, savedBy: _toggle(x.savedBy, uid, saved)) : x,
      ]);

  @override
  Future<void> addComment(Post p, Comment c) async => _posts.set([
        for (final x in _posts.items)
          x.id == p.id ? _copyPost(x, comments: [...x.comments, c]) : x,
      ]);

  @override
  Stream<List<PrayerRequest>> watchPrayers() => _prayers.watch();

  @override
  Future<void> addPrayer(AppUser user, String body,
          {bool anonymous = false}) async =>
      _prayers.set([
        PrayerRequest(
          id: _id(),
          authorId: user.uid,
          author: anonymous ? 'Anonymous' : user.name,
          body: body,
          time: DateTime.now(),
        ),
        ..._prayers.items,
      ]);

  @override
  Future<void> setPrayed(PrayerRequest r, String uid, bool prayed) async =>
      _prayers.set([
        for (final x in _prayers.items)
          x.id == r.id
              ? PrayerRequest(
                  id: x.id,
                  authorId: x.authorId,
                  author: x.author,
                  body: x.body,
                  time: x.time,
                  prayedBy: _toggle(x.prayedBy, uid, prayed),
                )
              : x,
      ]);

  @override
  Stream<List<Meeting>> watchMeetings() => _meetings.watch();

  @override
  Future<void> addMeeting(Meeting m) async => _meetings.set([
        ..._meetings.items,
        Meeting(
          id: _id(),
          hostId: m.hostId,
          host: m.host,
          title: m.title,
          description: m.description,
          type: m.type,
          start: m.start,
          link: m.link,
        ),
      ]..sort((a, b) => a.start.compareTo(b.start)));

  @override
  Future<void> deleteMeeting(Meeting m) async =>
      _meetings.set(_meetings.items.where((x) => x.id != m.id).toList());
}
