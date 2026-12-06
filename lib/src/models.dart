class AppUser {
  const AppUser({required this.uid, required this.name, required this.region});

  final String uid;
  final String name;
  final String region;

  AppUser copyWith({String? name, String? region}) =>
      AppUser(uid: uid, name: name ?? this.name, region: region ?? this.region);
}

class Comment {
  const Comment(this.author, this.text);

  final String author;
  final String text;
}

class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.author,
    required this.region,
    required this.body,
    required this.time,
    this.likedBy = const [],
    this.comments = const [],
  });

  Post copyWith({List<String>? likedBy, List<Comment>? comments}) => Post(
        id: id,
        authorId: authorId,
        author: author,
        region: region,
        body: body,
        time: time,
        likedBy: likedBy ?? this.likedBy,
        comments: comments ?? this.comments,
      );

  final String id;
  final String authorId;
  final String author;
  final String region;
  final String body;
  final DateTime time;
  final List<String> likedBy;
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
  bibleStudy('Bible study');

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

  bool get isPast => DateTime.now().isAfter(start.add(const Duration(hours: 3)));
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
  const Church(this.name, this.town, this.region, this.service);

  final String name;
  final String town;
  final String region;
  final String service;
}

class Verse {
  const Verse(this.reference, this.text, this.reflection);

  final String reference;
  final String text;
  final String reflection;
}

const regions = ['Hhohho', 'Manzini', 'Lubombo', 'Shiselweni'];
