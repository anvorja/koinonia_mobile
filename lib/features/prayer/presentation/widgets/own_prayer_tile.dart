import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/prayer.dart';
import '../providers/prayer_providers.dart';
import 'prayer_form.dart';
import 'prayer_text.dart';

class OwnPrayerTile extends ConsumerStatefulWidget {
  const OwnPrayerTile({super.key, required this.prayer});

  final OwnPrayer prayer;

  @override
  ConsumerState<OwnPrayerTile> createState() => _OwnPrayerTileState();
}

class _OwnPrayerTileState extends ConsumerState<OwnPrayerTile> with Attempt {
  bool _editing = false;

  Future<void> _change(Future<void> Function() action) =>
      changePrayers(ProviderScope.containerOf(context, listen: false), action);

  static String _describe(OwnPrayer prayer) => switch (prayer.status) {
    PrayerStatus.open =>
      prayer.about.audience == Audience.pastors
          ? 'Los pastores aún no la leen'
          : 'Solo tuya',
    PrayerStatus.received => 'Un pastor la leyó',
    PrayerStatus.inReview => 'Un pastor la leerá antes de publicarla',
    PrayerStatus.returned => 'Hay algo por cambiar: ${prayer.note ?? ''}',
    PrayerStatus.published => switch (prayer.until) {
      final until? when until.isAfter(DateTime.now()) =>
        '${prayer.about.audience == Audience.group ? 'Tu grupo' : 'La comunidad'} '
            'la ve hasta el ${formatDate(toChurchTime(until))}',
      _ => 'Su semana terminó y ya nadie más la ve',
    },
    PrayerStatus.ended => 'Terminada',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prayer = widget.prayer;
    final about = prayer.about;
    final repository = ref.watch(prayerRepositoryProvider);
    if (_editing) {
      return Padding(
        padding: AppTheme.blockPadding,
        child: PrayerForm(
          prayer: prayer,
          onClose: () => setState(() => _editing = false),
        ),
      );
    }
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          PrayerText(text: about.text, thanks: about.thanks),
          Text(_describe(prayer), style: theme.textTheme.labelLarge),
          Text(
            'La lee: ${about.audience.label.toLowerCase()}'
            '${about.anonymous ? ', sin tu nombre' : ''}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (error case final error?) FormError(error),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _editing = true),
                child: Text(
                  prayer.status == PrayerStatus.ended
                      ? 'Cambiar y volver a pedir'
                      : 'Cambiar',
                ),
              ),
              if (prayer.status == PrayerStatus.published)
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => attempt(
                          () => _change(() => repository.renew(prayer)),
                        ),
                  child: const Text('Dejarla 7 días desde hoy'),
                ),
              if (prayer.status != PrayerStatus.ended)
                ConfirmButton(
                  label: 'Terminar',
                  message: 'Los demás dejan de verla. Tú la conservas 90 días.',
                  confirmLabel: 'Sí, terminar',
                  onConfirm: () => _change(() => repository.end(prayer)),
                ),
              ConfirmButton(
                removes: true,
                label: 'Borrar',
                message:
                    'La borramos ahora y para siempre, también para quien la '
                    'guardó.',
                confirmLabel: 'Sí, borrar',
                onConfirm: () => _change(() => repository.delete(prayer.id)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
