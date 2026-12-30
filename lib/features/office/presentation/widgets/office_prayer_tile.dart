import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../prayer/domain/entities/prayer.dart';
import '../../../prayer/presentation/widgets/prayer_text.dart';
import '../../domain/entities/office_prayer.dart';
import '../providers/office_providers.dart';
import 'action_button.dart';
import 'text_action.dart';

/// A request with what the office can do with it.
class OfficePrayerTile extends StatelessWidget {
  const OfficePrayerTile({
    super.key,
    required this.prayer,
    this.published = false,
  });

  final OfficePrayer prayer;

  /// The community reads it now: the only thing to decide is to take it away.
  final bool published;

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
          else if (published)
            TextAction(
              label: 'Quitar de la comunidad',
              field: '¿Por qué la quitas?',
              help:
                  'La comunidad deja de verla. Quien la escribió leerá este '
                  'motivo y podrá corregirla.',
              maxLength: 300,
              removes: true,
              send: 'Quitar de la comunidad',
              onSend: (reason) => changeOffice(
                context,
                (office) => office.returnPrayer(prayer, reason),
              ),
            )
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
