import 'models.dart';

/// Show sample posts, live streams and notifications alongside real data.
/// Set to false once the app has real content.
const bool kDemoData = true;

const String demoPrefix = 'demo-';

List<String> _ids(int n) => List.generate(n, (i) => 'd$i');

Map<String, Reaction> _reacts(int green, int orange, int red) => {
  for (var i = 0; i < green; i++) 'g$i': Reaction.green,
  for (var i = 0; i < orange; i++) 'o$i': Reaction.orange,
  for (var i = 0; i < red; i++) 'r$i': Reaction.red,
};

List<Post> demoPosts() {
  final now = DateTime.now();
  return [
    Post(
      id: '${demoPrefix}p1',
      authorId: '${demoPrefix}u1',
      author: 'Nomsa Dlamini',
      church: 'Cathedral of St Mary',
      body:
          'Sivuke sibonga Nkulunkulu! What a blessed Sunday service. '
          '"This is the day the Lord has made; let us rejoice and be glad in it."',
      time: now.subtract(const Duration(minutes: 35)),
      imageUrl: 'https://picsum.photos/id/1018/900/600',
      reactions: _reacts(110, 14, 4),
      comments: const [
        Comment('Thabo Simelane', 'Amen! Siyabonga baba.'),
        Comment('Lindiwe M.', 'Such a powerful word today 🙏'),
        Comment('Gogo Mamba', 'God is faithful.'),
      ],
    ),
    Post(
      id: '${demoPrefix}p2',
      authorId: '${demoPrefix}u2',
      author: 'Thabo Simelane',
      church: 'Manzini Central Fellowship',
      body:
          'Youth fellowship this Friday at 5pm. Bring a friend and come ready '
          'to worship together. Snacks provided!',
      time: now.subtract(const Duration(hours: 3)),
      reactions: _reacts(55, 8, 1),
      comments: const [Comment('Sipho M.', 'We will be there!')],
    ),
    Post(
      id: '${demoPrefix}p3',
      authorId: '${demoPrefix}u3',
      author: 'Gogo Mamba',
      church: 'Lubombo Grace Chapel',
      body:
          'Praying for all families preparing for the new school year. '
          'He who began a good work in you will carry it on to completion.',
      time: now.subtract(const Duration(hours: 7)),
      imageUrl: 'https://picsum.photos/id/1043/900/600',
      reactions: _reacts(190, 20, 2),
      comments: const [
        Comment('Nomsa Dlamini', 'Amen gogo.'),
        Comment('Bheki D.', 'Thank you for the prayers.'),
      ],
    ),
    Post(
      id: '${demoPrefix}p4',
      authorId: '${demoPrefix}u4',
      author: 'Pastor Sibusiso Nxumalo',
      church: 'Nhlangano Hope Church',
      body:
          'Testimony: after 3 years of waiting, our church building roof is '
          'finally done. Thank you to everyone who gave and prayed. To God '
          'be the glory!',
      time: now.subtract(const Duration(days: 1, hours: 2)),
      reactions: _reacts(325, 12, 3),
      comments: const [Comment('Lindiwe M.', 'Glory to God!')],
    ),
    Post(
      id: '${demoPrefix}p5',
      authorId: '${demoPrefix}u5',
      author: 'Lindiwe Mabuza',
      church: 'Ezulwini Valley Assembly',
      body:
          'Anyone joining the Bible study on the book of Ruth this week? '
          'Looking for a few more people to read along.',
      time: now.subtract(const Duration(days: 2)),
      reactions: _reacts(30, 6, 1),
    ),
  ];
}

List<PrayerRequest> demoPrayers() {
  final now = DateTime.now();
  return [
    PrayerRequest(
      id: '${demoPrefix}r1',
      authorId: '${demoPrefix}u9',
      author: 'Anonymous',
      body: 'Please pray for my mother who is recovering in hospital.',
      time: now.subtract(const Duration(hours: 2)),
      prayedBy: _ids(46),
    ),
    PrayerRequest(
      id: '${demoPrefix}r2',
      authorId: '${demoPrefix}u6',
      author: 'Sipho M.',
      body: 'Pray for guidance as I start a new job next week.',
      time: now.subtract(const Duration(hours: 9)),
      prayedBy: _ids(21),
    ),
    PrayerRequest(
      id: '${demoPrefix}r3',
      authorId: '${demoPrefix}u7',
      author: 'Zanele K.',
      body:
          'Our family is going through a hard season. We ask for peace and '
          'provision.',
      time: now.subtract(const Duration(days: 1)),
      prayedBy: _ids(89),
    ),
  ];
}

List<Meeting> demoMeetings() {
  final now = DateTime.now();
  const link = 'https://meet.jit.si/Fountain-demo';
  return [
    Meeting(
      id: '${demoPrefix}m1',
      hostId: '${demoPrefix}u4',
      host: 'Pastor Sibusiso Nxumalo',
      title: 'Sunday Praise & Worship Service',
      description: 'Join us live for worship and a message on grace.',
      type: MeetingType.sermon,
      start: now.subtract(const Duration(minutes: 25)),
      link: link,
      viewers: 248,
    ),
    Meeting(
      id: '${demoPrefix}m2',
      hostId: '${demoPrefix}u8',
      host: 'Mama Dube',
      title: 'Midweek Prayer Chain',
      description: 'A quiet hour of intercession for our nation.',
      type: MeetingType.prayer,
      start: now.subtract(const Duration(minutes: 10)),
      link: link,
      viewers: 73,
    ),
    Meeting(
      id: '${demoPrefix}m3',
      hostId: '${demoPrefix}u2',
      host: 'Thabo Simelane',
      title: 'Youth Bible Study: Ruth',
      description: 'Chapters 1–2. Bring your Bible and questions.',
      type: MeetingType.bibleStudy,
      start: now.add(const Duration(days: 1, hours: 3)),
      link: link,
    ),
    Meeting(
      id: '${demoPrefix}m4',
      hostId: '${demoPrefix}u4',
      host: 'Pastor Sibusiso Nxumalo',
      title: 'Evening Sermon: Living Water',
      description: 'Drawing from John 4 — Jesus and the woman at the well.',
      type: MeetingType.sermon,
      start: now.add(const Duration(days: 3, hours: 1)),
      link: link,
    ),
  ];
}

List<AppNotification> demoNotifications() {
  final now = DateTime.now();
  return [
    AppNotification(
      id: 'n1',
      kind: NotificationKind.live,
      title: 'Live now',
      body: 'Pastor Sibusiso Nxumalo started Sunday Praise & Worship Service.',
      time: now.subtract(const Duration(minutes: 25)),
    ),
    AppNotification(
      id: 'n2',
      kind: NotificationKind.like,
      title: 'Nomsa Dlamini and 24 others',
      body: 'liked your post.',
      time: now.subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n3',
      kind: NotificationKind.comment,
      title: 'Thabo Simelane',
      body: 'commented: "Amen! Siyabonga baba."',
      time: now.subtract(const Duration(hours: 4)),
    ),
    AppNotification(
      id: 'n4',
      kind: NotificationKind.prayer,
      title: '12 people prayed',
      body: 'for your prayer request.',
      time: now.subtract(const Duration(hours: 8)),
      unread: false,
    ),
    AppNotification(
      id: 'n5',
      kind: NotificationKind.reminder,
      title: 'Reminder',
      body: 'Youth Bible Study: Ruth starts tomorrow at 3pm.',
      time: now.subtract(const Duration(days: 1)),
      unread: false,
    ),
  ];
}
