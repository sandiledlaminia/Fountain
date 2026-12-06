import '../models.dart';

/// Data layer used by [AppState]. Implemented by Firebase and an in-memory fake.
abstract class Backend {
  Stream<AppUser?> authChanges();
  Future<void> signIn(String email, String password);
  /// Signs in with Google, creating a profile on first use.
  Future<void> signInWithGoogle();
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String region,
  });
  Future<void> signOut();
  Future<void> updateProfile(AppUser user);

  Stream<List<Post>> watchPosts();
  Future<void> addPost(AppUser user, String body);
  Future<void> setLiked(Post post, String uid, bool liked);
  Future<void> addComment(Post post, Comment comment);

  Stream<List<PrayerRequest>> watchPrayers();
  Future<void> addPrayer(AppUser user, String body, {bool anonymous = false});
  Future<void> setPrayed(PrayerRequest request, String uid, bool prayed);

  Stream<List<Meeting>> watchMeetings();
  Future<void> addMeeting(Meeting meeting);
  Future<void> deleteMeeting(Meeting meeting);
}

/// Error with a message that is safe to show to the user.
class BackendException implements Exception {
  BackendException(this.message);
  final String message;
  @override
  String toString() => message;
}
