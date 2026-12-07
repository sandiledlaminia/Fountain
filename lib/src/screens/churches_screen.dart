import 'package:material_ui/material_ui.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_state.dart';
import '../models.dart';
import '../top_bar.dart';
import '../widgets.dart';

class ChurchesScreen extends StatelessWidget {
  const ChurchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final list = AppScope.of(context).churches;
    return Scaffold(
      appBar: const FountainAppBar(title: 'Churches'),
      body: ContentWidth(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 120),
          itemCount: list.length,
          itemBuilder: (_, i) => _ChurchTile(church: list[i]),
        ),
      ),
    );
  }
}

class _ChurchTile extends StatelessWidget {
  const _ChurchTile({required this.church});

  final Church church;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(Iconsax.building_4, color: scheme.primary),
        ),
        title: Text(
          church.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Iconsax.location, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(church.town, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Iconsax.clock, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      church.service,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
