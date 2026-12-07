import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../models.dart';
import '../top_bar.dart';
import '../widgets.dart';

Future<void> openMeetingLink(BuildContext context, String link) async {
  final uri = Uri.tryParse(link);
  final ok =
      uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the meeting link.')),
    );
  }
}

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final upcoming = state.meetings.where((m) => !m.isPast).toList();
    return Scaffold(
      appBar: const FountainAppBar(title: 'Meetings'),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        icon: const Icon(Iconsax.video_add),
        label: const Text('Schedule'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ScheduleMeetingScreen(),
          ),
        ),
      ),
      body: ContentWidth(
        child: upcoming.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No upcoming sermons or prayer meetings yet.\n'
                    'Tap Schedule to host one.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
                itemCount: upcoming.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _MeetingCard(meeting: upcoming[i]),
              ),
      ),
    );
  }
}

String _formatStart(BuildContext context, DateTime d) {
  final t = TimeOfDay.fromDateTime(d).format(context);
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${months[d.month - 1]} · $t';
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final isHost = meeting.hostId == state.user?.uid;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(meeting.type.label),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 8),
                if (meeting.isLive)
                  Chip(
                    avatar: const Icon(
                      Icons.circle,
                      size: 10,
                      color: Color(0xFFE5484D),
                    ),
                    label: Text(
                      meeting.viewers > 0
                          ? 'Live · ${compact(meeting.viewers)} watching'
                          : 'Live / starting',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                const Spacer(),
                if (isHost)
                  IconButton(
                    tooltip: 'Cancel meeting',
                    icon: const Icon(Iconsax.trash),
                    onPressed: () => state.cancelMeeting(meeting),
                  ),
              ],
            ),
            Text(meeting.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              '${_formatStart(context, meeting.start)} · hosted by ${meeting.host}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (meeting.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(meeting.description),
            ],
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => openMeetingLink(context, meeting.link),
              icon: const Icon(Iconsax.video),
              label: Text(isHost ? 'Start meeting' : 'Join'),
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduleMeetingScreen extends StatefulWidget {
  const ScheduleMeetingScreen({super.key});

  @override
  State<ScheduleMeetingScreen> createState() => _ScheduleMeetingScreenState();
}

class _ScheduleMeetingScreenState extends State<ScheduleMeetingScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _link = TextEditingController();
  MeetingType _type = MeetingType.sermon;
  late DateTime _start = _defaultStart();
  bool _busy = false;
  String? _error;

  static DateTime _defaultStart() {
    final n = DateTime.now().add(const Duration(hours: 1));
    return DateTime(n.year, n.month, n.day, n.hour);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(
        () => _start = DateTime(
          d.year,
          d.month,
          d.day,
          _start.hour,
          _start.minute,
        ),
      );
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (t != null) {
      setState(
        () => _start = DateTime(
          _start.year,
          _start.month,
          _start.day,
          t.hour,
          t.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final state = AppScope.of(context);
    final nav = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await state.scheduleMeeting(
        title: _title.text.trim(),
        description: _description.text.trim(),
        type: _type,
        start: _start,
        link: _link.text,
      );
      nav.pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule a meeting')),
      body: ContentWidth(
        maxWidth: 560,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<MeetingType>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final t in MeetingType.values)
                    DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Iconsax.calendar, size: 18),
                      label: Text(
                        '${_start.day}/${_start.month}/${_start.year}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Iconsax.clock, size: 18),
                      label: Text(
                        TimeOfDay.fromDateTime(_start).format(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _link,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Meeting link (optional)',
                  helperText:
                      'Leave empty to create a free Jitsi Meet room. '
                      'Or paste a Zoom / Google Meet link.',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  final u = Uri.tryParse(t);
                  return u != null && u.scheme == 'https' && u.host.isNotEmpty
                      ? null
                      : 'Enter a valid https:// link';
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: const Text('Schedule'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
