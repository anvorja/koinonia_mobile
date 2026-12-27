import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/prayer.dart';
import '../providers/prayer_providers.dart';
import '../widgets/own_prayer_tile.dart';
import '../widgets/prayer_form.dart';

class OwnPrayersPage extends ConsumerStatefulWidget {
  const OwnPrayersPage({super.key});

  @override
  ConsumerState<OwnPrayersPage> createState() => _OwnPrayersPageState();
}

class _OwnPrayersPageState extends ConsumerState<OwnPrayersPage> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SubPage(
      title: 'Tus peticiones',
      description:
          'Tú decides quién las lee, y puedes borrarlas cuando quieras.',
      onRefresh: () async => ref.invalidate(ownPrayersProvider),
      children: [
        if (_writing)
          PrayerForm(onClose: () => setState(() => _writing = false))
        else
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () => setState(() => _writing = true),
              child: const Text('Escribir una petición'),
            ),
          ),
        const SizedBox(height: 28),
        AsyncSection<OwnPrayer>(
          value: ref.watch(ownPrayersProvider),
          empty: 'Todavía no has escrito ninguna.',
          onRetry: () => ref.invalidate(ownPrayersProvider),
          builder: (prayers) => Panel(
            children: [
              for (final prayer in prayers)
                OwnPrayerTile(key: ValueKey(prayer.id), prayer: prayer),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Una petición puede tardar días en leerse. Si alguien está en '
          'peligro, llama al 123.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
