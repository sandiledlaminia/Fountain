import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../app_state.dart';
import '../models.dart';
import '../top_bar.dart';
import '../widgets.dart';

class ChurchesScreen extends StatefulWidget {
  const ChurchesScreen({super.key});

  @override
  State<ChurchesScreen> createState() => _ChurchesScreenState();
}

class _ChurchesScreenState extends State<ChurchesScreen> {
  String? _region;

  @override
  Widget build(BuildContext context) {
    final all = AppScope.of(context).churches;
    final list =
        _region == null ? all : all.where((c) => c.region == _region).toList();
    return Scaffold(
      appBar: const FountainAppBar(title: 'Churches'),
      body: ContentWidth(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final r in [null, ...regions])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(r ?? 'All'),
                        selected: _region == r,
                        onSelected: (_) => setState(() => _region = r),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 120),
                itemCount: list.length,
                itemBuilder: (_, i) => _ChurchTile(church: list[i]),
              ),
            ),
          ],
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
                    child: Text(
                      '${church.town}, ${church.region}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Iconsax.clock, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(church.service, overflow: TextOverflow.ellipsis),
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
