import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'screens/churches_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/meetings_screen.dart';
import 'screens/prayer_screen.dart';

class _Dest {
  const _Dest(this.label, this.icon);

  final String label;
  final IconData icon;
}

const _dests = [
  _Dest('Home', Iconsax.home_2),
  _Dest('Prayer', Iconsax.heart_tick),
  _Dest('Meetings', Iconsax.video),
  _Dest('Churches', Iconsax.building_4),
];

const _pages = <Widget>[
  FeedScreen(),
  PrayerScreen(),
  MeetingsScreen(),
  ChurchesScreen(),
];

/// Frosted glass bottom navigation on phones; navigation rail on tablets / iPads.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scheme = Theme.of(context).colorScheme;
    final body = IndexedStack(index: _index, children: _pages);

    if (width < 600) {
      // Scaffold only lifts FABs by viewPadding, so reserve the nav bar height.
      final mq = MediaQuery.of(context);
      final padded = MediaQuery(
        data: mq.copyWith(
          viewPadding: mq.viewPadding.copyWith(bottom: mq.viewPadding.bottom + 80),
        ),
        child: SafeArea(bottom: false, child: body),
      );
      return Scaffold(
        extendBody: true,
        body: padded,
        bottomNavigationBar: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: 0.55),
                border: Border(
                  top: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                destinations: [
                  for (final d in _dests)
                    NavigationDestination(icon: Icon(d.icon), label: d.label),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              extended: width >= 1000,
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Icon(Icons.water_drop, size: 30, color: scheme.primary),
              ),
              destinations: [
                for (final d in _dests)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label),
                  ),
              ],
            ),
            VerticalDivider(width: 1, color: scheme.outlineVariant),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
