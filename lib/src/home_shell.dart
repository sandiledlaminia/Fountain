import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'app_state.dart';
import 'models.dart';
import 'screens/churches_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/meetings_screen.dart';
import 'screens/prayer_screen.dart';
import 'widgets.dart';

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

/// Floating bottom navigation on phones; navigation rail on tablets / iPads.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  bool _hidden = false;
  late final AnimationController _switch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _switchCurve = CurvedAnimation(
    parent: _switch,
    curve: Curves.easeOutCubic,
  );

  @override
  void dispose() {
    _switch.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == _index) return;
    setState(() {
      _index = i;
      _hidden = false;
    });
    _switch.forward(from: 0);
  }

  // Hide the floating bars while scrolling down, reveal them on scroll up.
  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollUpdateNotification) {
      final delta = n.scrollDelta ?? 0;
      var hidden = _hidden;
      if (n.metrics.pixels <= 0 || delta < -2) {
        hidden = false;
      } else if (delta > 2) {
        hidden = true;
      }
      if (hidden != _hidden) setState(() => _hidden = hidden);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scheme = Theme.of(context).colorScheme;
    final body = FadeTransition(
      opacity: _switchCurve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(_switchCurve),
        child: IndexedStack(
          index: _index,
          children: [
            FeedScreen(isActive: _index == 0),
            const PrayerScreen(),
            const MeetingsScreen(),
            const ChurchesScreen(),
          ],
        ),
      ),
    );

    if (width < 600) {
      // Scaffold only lifts FABs by viewPadding, so reserve the nav bar height.
      final mq = MediaQuery.of(context);
      final navHeight = math.max(60.0, mq.textScaler.scale(11) * 2.2 + 32);
      final composeSlot = _index == 0 ? _composeHeight + 8 : 0.0;
      final padded = MediaQuery(
        data: mq.copyWith(
          viewPadding: mq.viewPadding.copyWith(
            bottom: mq.viewPadding.bottom + navHeight + 24 + composeSlot,
          ),
        ),
        child: SafeArea(bottom: false, child: body),
      );
      return Scaffold(
        extendBody: true,
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: Stack(
            children: [
              Positioned.fill(child: padded),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: mq.viewPadding.bottom + 12 + navHeight + 16,
                child: const IgnorePointer(child: EdgeBlur()),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeInOutCubic,
                      alignment: Alignment.bottomCenter,
                      child: _index == 0
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: IgnorePointer(
                                ignoring: _hidden,
                                child: AnimatedSlide(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeInOutCubic,
                                  offset: _hidden
                                      ? const Offset(0, 1.2)
                                      : Offset.zero,
                                  child: AnimatedOpacity(
                                    duration: const Duration(
                                      milliseconds: 280,
                                    ),
                                    curve: Curves.easeInOut,
                                    opacity: _hidden ? 0 : 1,
                                    child: const _ComposeRow(),
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    _GlassPill(
                      fillKey: const ValueKey('glass-fill'),
                      child: SizedBox(
                        key: const ValueKey('floating-navigation'),
                        height: navHeight,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              for (var i = 0; i < _dests.length; i++)
                                Expanded(
                                  child: _NavigationItem(
                                    destination: _dests[i],
                                    selected: _index == i,
                                    onTap: () => _select(i),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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
              onDestinationSelected: _select,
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

const _composeHeight = 48.0;

/// Translucent, blurred rounded bar shared by the compose bar and navigation.
class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.child, this.fillKey});

  final Widget child;
  final Key? fillKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 8,
      color: Colors.transparent,
      shadowColor: scheme.shadow.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(40),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: DecoratedBox(
            key: fillKey,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: 0.12),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _ComposeRow extends StatelessWidget {
  const _ComposeRow();

  Future<void> _goLive(
    BuildContext context,
    MeetingType type,
    String title,
  ) async {
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.scheduleMeeting(
        title: title,
        description: '',
        type: type,
        start: DateTime.now(),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('$title started. Find it under Meetings.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not start: $e')));
    }
  }

  void _openActions(BuildContext context) {
    final name = AppScope.of(context).user?.name ?? 'Community';
    final nav = Navigator.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('action-go-live'),
              leading: const Icon(Icons.sensors),
              title: const Text('Host a live now'),
              onTap: () {
                Navigator.pop(sheet);
                _goLive(context, MeetingType.sermon, '$name is live');
              },
            ),
            ListTile(
              key: const ValueKey('action-schedule'),
              leading: const Icon(Iconsax.calendar),
              title: const Text('Schedule a live event'),
              onTap: () {
                Navigator.pop(sheet);
                nav.push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ScheduleMeetingScreen(),
                  ),
                );
              },
            ),
            ListTile(
              key: const ValueKey('action-hangout'),
              leading: const Icon(Iconsax.people),
              title: const Text('Start an online hangout'),
              onTap: () {
                Navigator.pop(sheet);
                _goLive(context, MeetingType.hangout, '$name\'s hangout');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        const Expanded(child: _ComposeBar()),
        const SizedBox(width: 8),
        _GlassPill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey('live-actions'),
              customBorder: const CircleBorder(),
              onTap: () => _openActions(context),
              child: SizedBox(
                width: _composeHeight,
                height: _composeHeight,
                child: Icon(Iconsax.video, color: scheme.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ComposeBar extends StatelessWidget {
  const _ComposeBar();

  Future<void> _share(BuildContext context) async {
    final state = AppScope.of(context);
    final text = await askForText(
      context,
      title: 'Share with the community',
      hint: 'Encouragement, testimony, event…',
      action: 'Post',
    );
    if (text != null) state.addPost(text);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _GlassPill(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey('compose-bar'),
          borderRadius: BorderRadius.circular(40),
          onTap: () => _share(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _composeHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Iconsax.edit_2, size: 18, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Share something…',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Dest destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? scheme.primary.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(destination.icon, size: 21, color: color),
              const SizedBox(height: 2),
              Text(
                destination.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
