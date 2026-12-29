import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_prayer.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';
import '../widgets/office_prayer_tile.dart';

/// For who watches over the community without asking for prayer.
class PublishedPrayersPage extends StatelessWidget {
  const PublishedPrayersPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Oración',
    allowed: OfficeWork.prayers.isFor,
    builder: (_) => const _Published(),
  );
}

class _Published extends ConsumerWidget {
  const _Published();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: 'Oración',
    description:
        'Las peticiones que la comunidad lee ahora. No ves las que son solo '
        'para los pastores, para un grupo o para quien las escribió.',
    onRefresh: () async => ref.invalidate(publishedPrayersProvider),
    children: [
      AsyncSection<OfficePrayer>(
        value: ref.watch(publishedPrayersProvider),
        empty: 'Ahora no hay peticiones publicadas.',
        onRetry: () => ref.invalidate(publishedPrayersProvider),
        builder: (prayers) => Panel(
          children: [
            for (final prayer in prayers)
              OfficePrayerTile(
                key: ValueKey('${prayer.id}-${prayer.version}'),
                prayer: prayer,
                published: true,
              ),
          ],
        ),
      ),
    ],
  );
}
