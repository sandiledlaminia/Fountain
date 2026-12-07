import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:fountain/main.dart';
import 'package:fountain/src/backend/memory_backend.dart';
import 'package:fountain/src/models.dart';
import 'package:fountain/src/theme.dart';

const _me = AppUser(
  uid: 'me',
  name: 'Sandile',
  church: 'Manzini Central Fellowship',
);

void setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget app({AppUser? user, bool demo = false}) => FountainApp(
  backend: MemoryBackend(signedInAs: user),
  demo: demo,
);

void main() {
  test('light and dark themes use bold Inter typography', () {
    for (final brightness in Brightness.values) {
      final theme = buildTheme(brightness);
      for (final textTheme in [theme.textTheme, theme.primaryTextTheme]) {
        for (final style in [
          textTheme.displayLarge,
          textTheme.displayMedium,
          textTheme.displaySmall,
          textTheme.headlineLarge,
          textTheme.headlineMedium,
          textTheme.headlineSmall,
          textTheme.titleLarge,
          textTheme.titleMedium,
          textTheme.titleSmall,
          textTheme.bodyLarge,
          textTheme.bodyMedium,
          textTheme.bodySmall,
          textTheme.labelLarge,
          textTheme.labelMedium,
          textTheme.labelSmall,
        ]) {
          expect(style!.fontFamily, 'Inter');
          expect(
            style.fontWeight!.value,
            greaterThanOrEqualTo(FontWeight.w600.value),
          );
        }
        expect(textTheme.bodyMedium!.fontWeight, FontWeight.w600);
        expect(textTheme.titleMedium!.fontWeight, FontWeight.w700);
        expect(textTheme.headlineLarge!.fontWeight, FontWeight.w800);
      }
      expect(theme.appBarTheme.titleTextStyle!.fontFamily, 'Inter');
      expect(theme.appBarTheme.titleTextStyle!.fontWeight, FontWeight.w800);
    }
  });

  testWidgets('signs in, then can post', (tester) async {
    setSize(tester, const Size(400, 800));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'a@b.sz',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('floating-navigation')), findsOneWidget);
    expect(find.textContaining('Nomsa Dlamini'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('compose-bar')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hello fountain');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Hello fountain'), findsOneWidget);
  });

  testWidgets('phone navigation floats clear of the compose bar', (
    tester,
  ) async {
    setSize(tester, const Size(400, 800));
    tester.view.padding = const FakeViewPadding(bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    await tester.pumpWidget(app(user: _me));
    await tester.pumpAndSettle();

    final bar = tester.getRect(
      find.byKey(const ValueKey('floating-navigation')),
    );
    expect(bar.left, greaterThan(0));
    expect(bar.right, lessThan(400));
    expect(bar.bottom, lessThanOrEqualTo(776));
    expect(bar.height, 60);
    final glass = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('glass-fill')),
    );
    expect((glass.decoration as BoxDecoration).color!.a, lessThan(0.7));
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('glass-fill')),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Create'), findsNothing);

    await tester.tap(find.text('Prayer'));
    await tester.pumpAndSettle();
    expect(find.text('Prayer wall'), findsOneWidget);
    expect(tester.getRect(find.text('Request')).bottom, lessThan(bar.top));
  });

  testWidgets('compose bar sits above the nav, hides while scrolling', (
    tester,
  ) async {
    setSize(tester, const Size(400, 600));
    await tester.pumpWidget(app(user: _me, demo: true));
    await tester.pumpAndSettle();

    final compose = find.byKey(const ValueKey('compose-bar'));
    final nav = find.byKey(const ValueKey('floating-navigation'));
    expect(tester.getRect(compose).bottom, lessThan(tester.getRect(nav).top));
    final live = find.byKey(const ValueKey('live-actions'));
    expect(
      tester.getRect(compose).width,
      lessThan(
        tester
            .getRect(
              find.ancestor(of: nav, matching: find.byType(Material)).first,
            )
            .width,
      ),
    );
    expect(
      tester.getRect(live).left,
      greaterThan(tester.getRect(compose).right),
    );
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(of: compose, matching: find.byType(AnimatedOpacity))
              .first,
        )
        .opacity;
    expect(opacity(), 1);

    final gesture = await tester.startGesture(const Offset(200, 300));
    await gesture.moveBy(const Offset(0, -80));
    await tester.pump();
    expect(opacity(), 0);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(opacity(), 0);

    await tester.dragFrom(const Offset(200, 300), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(opacity(), 1);

    await tester.tap(compose);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'From the bar');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('From the bar'), findsOneWidget);
  });

  testWidgets('live actions button offers live, schedule and hangout', (
    tester,
  ) async {
    setSize(tester, const Size(400, 900));
    await tester.pumpWidget(app(user: _me));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('live-actions')));
    await tester.pumpAndSettle();
    expect(find.text('Host a live now'), findsOneWidget);
    expect(find.text('Start an online hangout'), findsOneWidget);
    await tester.tap(find.text('Schedule a live event'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule a meeting'), findsOneWidget);
  });

  testWidgets('settings switches the app font; feed tabs filter', (tester) async {
    setSize(tester, const Size(400, 900));
    await tester.pumpWidget(app(user: _me));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Follow people'), findsOneWidget);
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('No upcoming events.'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('font-Roboto')));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Font'))).textTheme.bodyMedium!.fontFamily, 'Roboto');
  });

  testWidgets('tapping a post avatar opens an X-style profile', (tester) async {
    setSize(tester, const Size(400, 900));
    await tester.pumpWidget(app(user: _me));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('post-avatar')).first);
    await tester.pumpAndSettle();
    expect(find.text('Follow'), findsOneWidget);
    expect(find.text('Posts'), findsWidgets);
    expect(find.text('Replies'), findsOneWidget);
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
  });

  testWidgets('posts are flat with traffic-light reactions and save', (
    tester,
  ) async {
    setSize(tester, const Size(400, 900));
    await tester.pumpWidget(app(user: _me));
    await tester.pumpAndSettle();

    expect(find.textContaining('Nomsa Dlamini'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.textContaining('Nomsa Dlamini'),
        matching: find.byType(Card),
      ),
      findsNothing,
    );
    expect(find.byIcon(Icons.favorite), findsNothing);

    final green = find.byKey(const ValueKey('react-green')).first;
    final red = find.byKey(const ValueKey('react-red')).first;
    Finder count(Finder dot, String n) =>
        find.descendant(of: dot, matching: find.text(n));
    expect(count(green, '2'), findsOneWidget);
    await tester.tap(green);
    await tester.pumpAndSettle();
    expect(count(green, '3'), findsOneWidget);

    // Dismissing the reason sheet registers nothing.
    await tester.tap(red);
    await tester.pumpAndSettle();
    expect(find.text('Why red?'), findsOneWidget);
    await tester.tap(find.text('Post reason'));
    await tester.pumpAndSettle();
    expect(find.text('Why red?'), findsNothing);
    expect(count(green, '3'), findsOneWidget);
    expect(count(red, '1'), findsNothing);

    // A reason registers the red reaction and becomes a public comment.
    await tester.tap(red);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'This is misleading');
    await tester.tap(find.text('Post reason'));
    await tester.pumpAndSettle();
    expect(count(red, '1'), findsOneWidget);
    expect(count(green, '2'), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.messageCircle).first);
    await tester.pumpAndSettle();
    expect(find.text('This is misleading'), findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('save-button')).first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from saved'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('repost-button')).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Reposted from Nomsa Dlamini'), findsOneWidget);
  });

  testWidgets('compact navigation remains usable with larger system text', (
    tester,
  ) async {
    setSize(tester, const Size(320, 800));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(user: _me));
    await tester.pumpAndSettle();

    final bar = find.byKey(const ValueKey('floating-navigation'));
    expect(tester.getSize(bar).height, greaterThan(60));
    for (final label in ['Home', 'Prayer', 'Meetings', 'Churches']) {
      final item = find.descendant(of: bar, matching: find.text(label));
      final target = find
          .ancestor(of: item, matching: find.byType(InkWell))
          .first;
      expect(tester.getSize(target).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(target).height, greaterThanOrEqualTo(48));
      await tester.tap(item);
      await tester.pumpAndSettle();
      final selection = find.ancestor(
        of: item,
        matching: find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.selected != null,
        ),
      );
      expect(
        tester.widget<Semantics>(selection.first).properties.selected,
        isTrue,
      );
    }
    expect(find.text('Cathedral of St Mary'), findsOneWidget);
  });

  testWidgets('rejects a bad password', (tester) async {
    setSize(tester, const Size(400, 800));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'a@b.sz',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('At least 6 characters'), findsOneWidget);
    expect(find.byKey(const ValueKey('floating-navigation')), findsNothing);
  });

  testWidgets('tablet shows navigation rail and meetings can be scheduled', (
    tester,
  ) async {
    setSize(tester, const Size(1200, 900));
    await tester.pumpWidget(app(user: _me));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);

    await tester.tap(find.text('Meetings'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No upcoming'), findsOneWidget);

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Sunday sermon',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Sunday sermon'), findsOneWidget);
    expect(find.text('Start meeting'), findsOneWidget);
  });

  testWidgets('demo data shows live streams and notifications', (tester) async {
    setSize(tester, const Size(400, 3000));
    await tester.pumpWidget(app(user: _me, demo: true));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('live-ring')), findsWidgets);
    expect(find.text('Live now'), findsNothing);
    expect(find.text('248 · Sunday Praise & Worship Service'), findsOneWidget);
    expect(find.text('73 · Midweek Prayer Chain'), findsOneWidget);
    expect(find.text('LIVE'), findsNWidgets(2));
    final carousel = find.byKey(const ValueKey('live-carousel'));
    expect(tester.getSize(carousel).height, 48);
    final secondBanner = find.text('73 · Midweek Prayer Chain');
    final before = tester.getTopLeft(secondBanner).dx;
    await tester.drag(carousel, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(secondBanner).dx, lessThan(before));
    expect(find.byType(Badge), findsOneWidget);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('live banners only show joinable meetings and open their link', (
    tester,
  ) async {
    setSize(tester, const Size(400, 800));
    final backend = MemoryBackend(signedInAs: _me);
    await backend.addMeeting(
      Meeting(
        hostId: 'host',
        host: 'Test host',
        title: 'Live prayer',
        description: '',
        type: MeetingType.prayer,
        start: DateTime.now(),
        link: 'invalid link',
      ),
    );
    await backend.addMeeting(
      Meeting(
        hostId: 'host',
        host: 'Test host',
        title: 'Future prayer',
        description: '',
        type: MeetingType.prayer,
        start: DateTime.now().add(const Duration(days: 1)),
        link: 'invalid link',
      ),
    );
    await tester.pumpWidget(FountainApp(backend: backend, demo: false));
    await tester.pumpAndSettle();

    expect(find.text('Live prayer'), findsOneWidget);
    expect(find.text('Future prayer'), findsNothing);
    await tester.tap(find.text('Live prayer'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open the meeting link.'), findsOneWidget);
  });

  testWidgets('live carousel accommodates enlarged system text', (
    tester,
  ) async {
    setSize(tester, const Size(320, 1600));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(user: _me, demo: true));
    await tester.pumpAndSettle();

    final carousel = find.byKey(const ValueKey('live-carousel'));
    expect(tester.getSize(carousel).height, greaterThan(48));
    await tester.drag(carousel, const Offset(-250, 0));
    await tester.pumpAndSettle();
    expect(find.text('73 · Midweek Prayer Chain'), findsOneWidget);
  });
}
