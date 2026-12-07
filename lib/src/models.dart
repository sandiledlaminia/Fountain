class AppUser {
  const AppUser({required this.uid, required this.name, required this.church});

  final String uid;
  final String name;

  /// Name of the church the user attends.
  final String church;

  AppUser copyWith({String? name, String? church}) =>
      AppUser(uid: uid, name: name ?? this.name, church: church ?? this.church);
}

/// Traffic-light reaction on a post. A [red] reaction needs a public reason.
enum Reaction { green, orange, red }

class Comment {
  const Comment(this.author, this.text, {this.red = false});

  final String author;
  final String text;

  /// True when this comment is the public reason for a red reaction.
  final bool red;
}

class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.author,
    required this.church,
    required this.body,
    required this.time,
    this.imageUrl,
    this.reactions = const {},
    this.savedBy = const [],
    this.comments = const [],
  });

  Post copyWith({
    Map<String, Reaction>? reactions,
    List<String>? savedBy,
    List<Comment>? comments,
  }) => Post(
    id: id,
    authorId: authorId,
    author: author,
    church: church,
    body: body,
    time: time,
    imageUrl: imageUrl,
    reactions: reactions ?? this.reactions,
    savedBy: savedBy ?? this.savedBy,
    comments: comments ?? this.comments,
  );

  int count(Reaction r) => reactions.values.where((e) => e == r).length;

  final String id;
  final String authorId;
  final String author;
  final String church;
  final String body;
  final DateTime time;
  final String? imageUrl;
  final Map<String, Reaction> reactions;
  final List<String> savedBy;
  final List<Comment> comments;
}

class PrayerRequest {
  const PrayerRequest({
    required this.id,
    required this.authorId,
    required this.author,
    required this.body,
    required this.time,
    this.prayedBy = const [],
  });

  PrayerRequest copyWith({List<String>? prayedBy}) => PrayerRequest(
    id: id,
    authorId: authorId,
    author: author,
    body: body,
    time: time,
    prayedBy: prayedBy ?? this.prayedBy,
  );

  final String id;
  final String authorId;
  final String author;
  final String body;
  final DateTime time;
  final List<String> prayedBy;
}

enum MeetingType {
  sermon('Online sermon'),
  prayer('Prayer meeting'),
  bibleStudy('Bible study'),
  hangout('Online hangout');

  const MeetingType(this.label);
  final String label;
}

class Meeting {
  const Meeting({
    this.id = '',
    required this.hostId,
    required this.host,
    required this.title,
    required this.description,
    required this.type,
    required this.start,
    required this.link,
    this.viewers = 0,
  });

  final String id;
  final String hostId;
  final String host;
  final String title;
  final String description;
  final MeetingType type;
  final DateTime start;
  final String link;
  final int viewers;

  /// Joinable from 15 minutes before the start until 3 hours after.
  bool get isLive {
    final now = DateTime.now();
    return now.isAfter(start.subtract(const Duration(minutes: 15))) &&
        now.isBefore(start.add(const Duration(hours: 3)));
  }

  bool get isPast =>
      DateTime.now().isAfter(start.add(const Duration(hours: 3)));
}

enum NotificationKind { like, comment, prayer, live, reminder }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.time,
    this.unread = true,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime time;
  final bool unread;

  AppNotification read() => AppNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    time: time,
    unread: false,
  );
}

class Church {
  const Church(this.name, this.town, this.service);

  final String name;
  final String town;
  final String service;
}

class Verse {
  const Verse(this.reference, this.text, this.reflection);

  final String reference;
  final String text;
  final String reflection;
}
