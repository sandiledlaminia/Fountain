import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fountain/main.dart';
import 'package:fountain/src/backend/memory_backend.dart';
import 'package:fountain/src/models.dart';

const _me = AppUser(uid: 'me', name: 'Sandile', region: 'Manzini');

void setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget app({AppUser? user, bool demo = false}) =>
    FountainApp(backend: MemoryBackend(signedInAs: user), demo: demo);

void main() {
  testWidgets('signs in, then can post', (tester) async {
    setSize(tester, const Size(400, 800));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'a@b.sz');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Nomsa Dlamini'), findsOneWidget);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hello fountain');
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Hello fountain'), findsOneWidget);
  });

  testWidgets('rejects a bad password', (tester) async {
    setSize(tester, const Size(400, 800));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'a@b.sz');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('At least 6 characters'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('tablet shows navigation rail and meetings can be scheduled',
      (tester) async {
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
    setSize(tester, const Size(400, 800));
    await tester.pumpWidget(app(user: _me, demo: true));
    await tester.pumpAndSettle();

    expect(find.text('Live now'), findsOneWidget);
    expect(find.text('Sunday Praise & Worship Service'), findsOneWidget);
    expect(find.byType(Badge), findsOneWidget);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);
  });
}
