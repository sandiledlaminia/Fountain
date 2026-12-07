import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_state.dart';
import '../top_bar.dart';
import '../widgets.dart';

class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final requests = state.prayerRequests;
    return Scaffold(
      appBar: const FountainAppBar(title: 'Prayer wall'),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        icon: const Icon(Iconsax.add),
        label: const Text('Request'),
        onPressed: () async {
          final text = await askForText(
            context,
            title: 'Share a prayer request',
            hint: 'How can we pray for you?',
            action: 'Submit',
          );
          if (text != null) state.addPrayerRequest(text);
        },
      ),
      body: ContentWidth(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
          itemCount: requests.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final r = requests[i];
            final prayed = state.hasPrayed(r);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Avatar(r.author, radius: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${r.author} · ${timeAgo(r.time)}',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      r.body,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      onPressed: () => state.togglePrayed(r),
                      icon: Icon(
                        prayed ? Iconsax.heart_tick : Iconsax.heart_add,
                        size: 20,
                      ),
                      label: Text(
                        prayed
                            ? 'You prayed · ${compact(r.prayedBy.length)}'
                            : 'I prayed · ${compact(r.prayedBy.length)}',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
