import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../models.dart';
import 'backend.dart';

class FirebaseBackend implements Backend {
  FirebaseBackend({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _posts =>
      _db.collection('posts');
  CollectionReference<Map<String, dynamic>> get _prayers =>
      _db.collection('prayers');
  CollectionReference<Map<String, dynamic>> get _meetings =>
      _db.collection('meetings');

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseAuthException catch (e) {
      throw BackendException(_authMessage(e));
    } on FirebaseException catch (e) {
      throw BackendException(e.message ?? 'Something went wrong.');
    }
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Choose a password with at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return e.message ?? 'Could not sign in.';
    }
  }

  @override
  Stream<AppUser?> authChanges() => _auth.authStateChanges().asyncMap((u) async {
        if (u == null) return null;
        String church = '';
        try {
          final doc = await _users.doc(u.uid).get();
          church = (doc.data()?['church'] as String?) ?? church;
        } on FirebaseException {
          // Leave the church blank if the profile can't be read.
        }
        return AppUser(
          uid: u.uid,
          name: u.displayName ?? u.email ?? 'Friend',
          church: church,
        );
      });

  @override
  Future<void> signIn(String email, String password) => _guard(
        () => _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
      );

  @override
  Future<void> signInWithGoogle() => _guard(() async {
        final provider = GoogleAuthProvider();
        final cred = kIsWeb
            ? await _auth.signInWithPopup(provider)
            : await _auth.signInWithProvider(provider);
        final user = cred.user;
        if (user == null) return;
        final doc = _users.doc(user.uid);
        if (!(await doc.get()).exists) {
          await doc.set({
            'name': user.displayName ?? user.email ?? 'Friend',
            'church': '',
          });
        }
      });

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String church,
  }) =>
      _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await cred.user!.updateDisplayName(name);
        await _users.doc(cred.user!.uid).set({'name': name, 'church': church});
      });

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> updateProfile(AppUser user) => _guard(() async {
        await _auth.currentUser?.updateDisplayName(user.name);
        await _users
            .doc(user.uid)
            .set({'name': user.name, 'church': user.church});
      });

  DateTime _time(Object? v) => v is Timestamp ? v.toDate() : DateTime.now();

  List<String> _strings(Object? v) =>
      v is List ? v.whereType<String>().toList() : const [];

  @override
  Stream<List<Post>> watchPosts() => _posts
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              Post(
                id: d.id,
                authorId: d['authorId'] as String? ?? '',
                author: d['author'] as String? ?? 'Friend',
                church: d['church'] as String? ?? '',
                body: d['body'] as String? ?? '',
                time: _time(d['createdAt']),
                reactions: _reactions(d['reactions']),
                savedBy: _strings(d['savedBy']),
                comments: [
                  for (final c in (d['comments'] as List? ?? const []))
                    if (c is Map)
                      Comment(
                        '${c['author'] ?? 'Friend'}',
                        '${c['text'] ?? ''}',
                        red: c['red'] == true,
                      ),
                ],
              ),
          ]);

  Map<String, Reaction> _reactions(Object? v) => {
        if (v is Map)
          for (final e in v.entries)
            for (final r in Reaction.values)
              if (r.name == e.value) '${e.key}': r,
      };

  @override
  Future<void> addPost(AppUser user, String body) => _guard(
        () => _posts.add({
          'authorId': user.uid,
          'author': user.name,
          'church': user.church,
          'body': body,
          'createdAt': FieldValue.serverTimestamp(),
          'reactions': <String, String>{},
          'savedBy': <String>[],
          'comments': <Map<String, String>>[],
        }),
      );

  @override
  Future<void> setReaction(
    Post post,
    String uid,
    Reaction? reaction, {
    Comment? reason,
  }) =>
      _guard(
        () => _posts.doc(post.id).update({
          'reactions.$uid':
              reaction == null ? FieldValue.delete() : reaction.name,
          if (reason != null)
            'comments': FieldValue.arrayUnion([
              {
                'author': reason.author,
                'text': reason.text,
                if (reason.red) 'red': true,
              },
            ]),
        }),
      );

  @override
  Future<void> setSaved(Post post, String uid, bool saved) => _guard(
        () => _posts.doc(post.id).update({
          'savedBy': saved
              ? FieldValue.arrayUnion([uid])
              : FieldValue.arrayRemove([uid]),
        }),
      );

  @override
  Future<void> addComment(Post post, Comment comment) => _guard(
        () => _posts.doc(post.id).update({
          'comments': FieldValue.arrayUnion([
            {'author': comment.author, 'text': comment.text},
          ]),
        }),
      );

  @override
  Stream<List<PrayerRequest>> watchPrayers() => _prayers
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              PrayerRequest(
                id: d.id,
                authorId: d['authorId'] as String? ?? '',
                author: d['author'] as String? ?? 'Anonymous',
                body: d['body'] as String? ?? '',
                time: _time(d['createdAt']),
                prayedBy: _strings(d['prayedBy']),
              ),
          ]);

  @override
  Future<void> addPrayer(AppUser user, String body, {bool anonymous = false}) =>
      _guard(
        () => _prayers.add({
          'authorId': user.uid,
          'author': anonymous ? 'Anonymous' : user.name,
          'body': body,
          'createdAt': FieldValue.serverTimestamp(),
          'prayedBy': <String>[],
        }),
      );

  @override
  Future<void> setPrayed(PrayerRequest request, String uid, bool prayed) =>
      _guard(
        () => _prayers.doc(request.id).update({
          'prayedBy': prayed
              ? FieldValue.arrayUnion([uid])
              : FieldValue.arrayRemove([uid]),
        }),
      );

  @override
  Stream<List<Meeting>> watchMeetings() =>
      _meetings.orderBy('start').snapshots().map((s) => [
            for (final d in s.docs)
              Meeting(
                id: d.id,
                hostId: d['hostId'] as String? ?? '',
                host: d['host'] as String? ?? 'Host',
                title: d['title'] as String? ?? '',
                description: d['description'] as String? ?? '',
                type: MeetingType.values.firstWhere(
                  (t) => t.name == d['type'],
                  orElse: () => MeetingType.sermon,
                ),
                start: _time(d['start']),
                link: d['link'] as String? ?? '',
              ),
          ]);

  @override
  Future<void> addMeeting(Meeting m) => _guard(
        () => _meetings.add({
          'hostId': m.hostId,
          'host': m.host,
          'title': m.title,
          'description': m.description,
          'type': m.type.name,
          'start': Timestamp.fromDate(m.start),
          'link': m.link,
        }),
      );

  @override
  Future<void> deleteMeeting(Meeting m) =>
      _guard(() => _meetings.doc(m.id).delete());
}
