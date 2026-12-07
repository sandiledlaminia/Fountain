import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backend/backend.dart';
import 'demo_data.dart';
import 'models.dart';
import 'theme.dart';

class AppState extends ChangeNotifier {
  AppState(this.backend, {this.demo = kDemoData}) {
    _authSub = backend.authChanges().listen(_onUser);
    _loadFont();
    if (demo) {
      _demoPosts = demoPosts();
      _demoPrayers = demoPrayers();
      _demoMeetings = demoMeetings();
      notifications = demoNotifications();
    }
  }

  final Backend backend;
  final bool demo;
  StreamSubscription<AppUser?>? _authSub;
  final List<StreamSubscription<Object?>> _dataSubs = [];

  String fontFamily = defaultFont;

  Future<void> _loadFont() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString('font');
      if (saved != null && appFonts.contains(saved) && saved != fontFamily) {
        fontFamily = saved;
        notifyListeners();
      }
    } catch (_) {
      // Preferences are unavailable (e.g. in tests); keep the default font.
    }
  }

  Future<void> setFont(String family) async {
    if (family == fontFamily) return;
    fontFamily = family;
    notifyListeners();
    try {
      await (await SharedPreferences.getInstance()).setString('font', family);
    } catch (_) {}
  }

  /// Ids of authors the signed-in user follows (kept on this device).
  final Set<String> following = {};

  void toggleFollow(String authorId) {
    if (!following.remove(authorId)) following.add(authorId);
    notifyListeners();
  }

  bool ready = false;
  AppUser? user;
  List<Post> _posts = const [];
  List<PrayerRequest> _prayers = const [];
  List<Meeting> _meetings = const [];
  List<Post> _demoPosts = const [];
  List<PrayerRequest> _demoPrayers = const [];
  List<Meeting> _demoMeetings = const [];
  List<AppNotification> notifications = const [];

  List<Post> get posts =>
      [..._posts, ..._demoPosts]..sort((a, b) => b.time.compareTo(a.time));

  List<PrayerRequest> get prayerRequests =>
      [..._prayers, ..._demoPrayers]..sort((a, b) => b.time.compareTo(a.time));

  List<Meeting> get meetings =>
      [..._meetings, ..._demoMeetings]
        ..sort((a, b) => a.start.compareTo(b.start));

  List<Meeting> get liveNow => meetings.where((m) => m.isLive).toList();

  int get unreadCount => notifications.where((n) => n.unread).length;

  void markAllRead() {
    notifications = [for (final n in notifications) n.read()];
    notifyListeners();
  }

  bool _isDemo(String id) => id.startsWith(demoPrefix);

  final List<Church> churches = const [
    Church('Cathedral of St Mary', 'Mbabane', 'Sun 8:00 & 10:00'),
    Church('Manzini Central Fellowship', 'Manzini', 'Sun 9:00'),
    Church('Lubombo Grace Chapel', 'Siteki', 'Sun 9:30'),
    Church('Nhlangano Hope Church', 'Nhlangano', 'Sun 10:00'),
    Church('Ezulwini Valley Assembly', 'Ezulwini', 'Sun 9:00'),
    Church('Matsapha Family Church', 'Matsapha', 'Sun 8:30'),
  ];

  static const List<Verse> verses = [
    Verse(
      'Psalm 46:1',
      'God is our refuge and strength, an ever-present help in trouble.',
      'Whatever you face today, you are not facing it alone.',
    ),
    Verse(
      'Philippians 4:6',
      'Do not be anxious about anything, but in every situation, by prayer '
          'and petition, present your requests to God.',
      'Bring it all to God, big and small.',
    ),
    Verse(
      'John 4:14',
      'Whoever drinks the water I give them will never thirst.',
      'Christ is the fountain that never runs dry.',
    ),
  ];

  Verse get verseOfTheDay =>
      verses[DateTime.now().difference(DateTime(2024)).inDays % verses.length];

  void _onUser(AppUser? u) {
    final changedAccount = u?.uid != user?.uid;
    user = u;
    ready = true;
    if (changedAccount) {
      _cancelData();
      _posts = const [];
      _prayers = const [];
      _meetings = const [];
      if (u != null) {
        _dataSubs.addAll([
          backend.watchPosts().listen((v) => _set(() => _posts = v)),
          backend.watchPrayers().listen((v) => _set(() => _prayers = v)),
          backend.watchMeetings().listen((v) => _set(() => _meetings = v)),
        ]);
      }
    }
    notifyListeners();
  }

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  void _cancelData() {
    for (final s in _dataSubs) {
      s.cancel();
    }
    _dataSubs.clear();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _cancelData();
    super.dispose();
  }

  // Auth
  Future<void> signIn(String email, String password) =>
      backend.signIn(email, password);

  Future<void> signInWithGoogle() => backend.signInWithGoogle();

  Future<void> signUp(
    String email,
    String password,
    String name,
    String church,
  ) => backend.signUp(
    email: email,
    password: password,
    name: name,
    church: church,
  );

  Future<void> signOut() => backend.signOut();

  Future<void> updateProfile(String name, String church) =>
      backend.updateProfile(user!.copyWith(name: name, church: church));

  // Feed
  bool isSaved(Post p) => p.savedBy.contains(user?.uid);

  Reaction? reactionOf(Post p) => p.reactions[user?.uid];

  Future<void> addPost(String body) => backend.addPost(user!, body);

  void _updateDemo(Post p, Post Function(Post) change) {
    _demoPosts = [for (final x in _demoPosts) x.id == p.id ? change(x) : x];
    notifyListeners();
  }

  /// Tapping the current reaction clears it. [reason] is the public comment
  /// that must accompany a red reaction; without it nothing is registered.
  Future<void> react(Post p, Reaction reaction, {String? reason}) async {
    final uid = user!.uid;
    final next = reactionOf(p) == reaction ? null : reaction;
    final text = reason?.trim();
    if (next == Reaction.red && (text == null || text.isEmpty)) return;
    final comment = next == Reaction.red
        ? Comment(user!.name, text!, red: true)
        : null;
    if (_isDemo(p.id)) {
      _updateDemo(
        p,
        (x) => x.copyWith(
          reactions: {
            for (final e in x.reactions.entries)
              if (e.key != uid) e.key: e.value,
            uid: ?next,
          },
          comments: comment == null ? null : [...x.comments, comment],
        ),
      );
      return;
    }
    return backend.setReaction(p, uid, next, reason: comment);
  }

  Future<void> toggleSaved(Post p) async {
    final uid = user!.uid;
    final saved = !isSaved(p);
    if (_isDemo(p.id)) {
      _updateDemo(
        p,
        (x) => x.copyWith(
          savedBy: saved
              ? [...x.savedBy, uid]
              : x.savedBy.where((e) => e != uid).toList(),
        ),
      );
      return;
    }
    return backend.setSaved(p, uid, saved);
  }

  Future<void> addComment(Post p, String text) async {
    final c = Comment(user!.name, text);
    if (_isDemo(p.id)) {
      _demoPosts = [
        for (final x in _demoPosts)
          x.id == p.id ? x.copyWith(comments: [...x.comments, c]) : x,
      ];
      notifyListeners();
      return;
    }
    return backend.addComment(p, c);
  }

  // Prayer
  bool hasPrayed(PrayerRequest r) => r.prayedBy.contains(user?.uid);

  Future<void> addPrayerRequest(String body, {bool anonymous = false}) =>
      backend.addPrayer(user!, body, anonymous: anonymous);

  Future<void> togglePrayed(PrayerRequest r) async {
    if (_isDemo(r.id)) {
      final uid = user!.uid;
      final next = hasPrayed(r)
          ? r.prayedBy.where((e) => e != uid).toList()
          : [...r.prayedBy, uid];
      _demoPrayers = [
        for (final x in _demoPrayers)
          x.id == r.id ? x.copyWith(prayedBy: next) : x,
      ];
      notifyListeners();
      return;
    }
    return backend.setPrayed(r, user!.uid, !hasPrayed(r));
  }

  // Meetings
  Future<void> scheduleMeeting({
    required String title,
    required String description,
    required MeetingType type,
    required DateTime start,
    String? link,
  }) {
    final custom = link?.trim() ?? '';
    return backend.addMeeting(
      Meeting(
        hostId: user!.uid,
        host: user!.name,
        title: title,
        description: description,
        type: type,
        start: start,
        link: custom.isNotEmpty ? custom : _newRoomLink(),
      ),
    );
  }

  Future<void> cancelMeeting(Meeting m) async {
    if (_isDemo(m.id)) {
      _demoMeetings = _demoMeetings.where((x) => x.id != m.id).toList();
      notifyListeners();
      return;
    }
    return backend.deleteMeeting(m);
  }

  String _newRoomLink() {
    const chars = 'abcdefghijkmnpqrstuvwxyz23456789';
    final rnd = Random.secure();
    final id = List.generate(
      10,
      (_) => chars[rnd.nextInt(chars.length)],
    ).join();
    return 'https://meet.jit.si/Fountain-$id';
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'now';
  if (d.inHours < 1) return '${d.inMinutes}m';
  if (d.inDays < 1) return '${d.inHours}h';
  return '${d.inDays}d';
}
