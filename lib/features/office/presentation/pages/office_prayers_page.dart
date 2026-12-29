import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../prayer/domain/entities/prayer.dart';
import '../../../prayer/presentation/widgets/prayer_text.dart';
import '../../domain/entities/office_prayer.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/action_button.dart';
import '../widgets/office_gate.dart';
import '../widgets/text_action.dart';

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
              _Prayer(
                key: ValueKey('${prayer.id}-${prayer.version}'),
                prayer: prayer,
              ),
          ],
        ),
      ),
    ],
  );
}

class _Prayer extends StatelessWidget {
  const _Prayer({super.key, required this.prayer});

  final OfficePrayer prayer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final whoReads = switch (prayer.audience) {
      Audience.onlyMe => 'Privada',
      Audience.pastors => 'Solo para los pastores',
      Audience.group => 'Para un grupo en hogares',
      Audience.community => 'Para la comunidad',
    };
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            prayer.anonymous
                ? 'No quiso mostrar su nombre'
                : prayer.author ?? 'Sin nombre',
            style: theme.textTheme.titleMedium,
          ),
          PrayerText(text: prayer.text, thanks: prayer.thanks),
          Text(
            '$whoReads. ${formatDate(toChurchTime(prayer.sentAt))}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (prayer.flagged)
            Text(
              '${prayer.audience == Audience.group ? 'Su grupo' : 'La comunidad'} '
              'la ve ahora. Alguien pidió leerla de nuevo.',
              style: theme.textTheme.labelLarge,
            ),
          const SizedBox(height: 4),
          if (prayer.own)
            const Text('La tuya la debe revisar otra persona.')
          else if (prayer.audience == Audience.pastors)
            ActionButton(
              label: 'Ya la leí',
              onPressed: () => changeOffice(
                context,
                (office) => office.receivePrayer(prayer),
              ),
            )
          else ...[
            ActionButton(
              label: prayer.flagged ? 'Dejarla publicada' : 'Publicar',
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.go,
                foregroundColor: AppTheme.onGo,
              ),
              onPressed: () => changeOffice(
                context,
                (office) => office.publishPrayer(prayer),
              ),
            ),
            TextAction(
              label: 'Devolver',
              field: '¿Qué debe cambiar?',
              help: 'Lo leerá la persona que la escribió.',
              maxLength: 300,
              send: 'Devolver',
              onSend: (reason) => changeOffice(
                context,
                (office) => office.returnPrayer(prayer, reason),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
