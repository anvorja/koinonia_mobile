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

class OfficePrayersPage extends StatelessWidget {
  const OfficePrayersPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.prayers.label,
    allowed: OfficeWork.prayers.isFor,
    builder: (_) => const _Waiting(),
  );
}

class _Waiting extends ConsumerWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: OfficeWork.prayers.label,
    description:
        'Antes de publicar una, revisa que no nombre a nadie más ni traiga '
        'teléfonos, direcciones o cuentas.',
    onRefresh: () async => ref.invalidate(officePrayersProvider),
    children: [
      AsyncSection<OfficePrayer>(
        value: ref.watch(officePrayersProvider),
        empty: 'No hay peticiones por leer.',
        onRetry: () => ref.invalidate(officePrayersProvider),
        builder: (prayers) => Panel(
          children: [
            for (final prayer in prayers)
              OfficePrayerTile(
                key: ValueKey('${prayer.id}-${prayer.version}'),
                prayer: prayer,
              ),
          ],
        ),
      ),
    ],
  );
}
