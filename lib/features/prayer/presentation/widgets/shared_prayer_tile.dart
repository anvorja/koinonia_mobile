import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/prayer.dart';
import '../providers/prayer_providers.dart';
import 'prayer_text.dart';

class SharedPrayerTile extends ConsumerStatefulWidget {
  const SharedPrayerTile({super.key, required this.prayer});

  final SharedPrayer prayer;

  @override
  ConsumerState<SharedPrayerTile> createState() => _SharedPrayerTileState();
}

class _SharedPrayerTileState extends ConsumerState<SharedPrayerTile>
    with Attempt {
  bool _flagged = false;

  Future<void> _keep() {
    final container = ProviderScope.containerOf(context, listen: false);
    final prayer = widget.prayer;
    return attempt(
      () => changePrayers(
        container,
        () => ref
            .read(prayerRepositoryProvider)
            .keep(prayer.id, saved: !prayer.saved),
      ),
    );
  }

  Future<void> _flag() async {
    await ref.read(prayerRepositoryProvider).flag(widget.prayer.id);
    if (mounted) setState(() => _flagged = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prayer = widget.prayer;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            '${prayer.author ?? (prayer.group == null ? 'Alguien de la comunidad' : 'Alguien del grupo')}'
            '${prayer.own ? ' (tú)' : ''}',
            style: theme.textTheme.titleMedium,
          ),
          if (prayer.group case final group?)
            Text(
              'Solo la ve tu grupo: $group',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          PrayerText(text: prayer.text, thanks: prayer.thanks),
          if (error case final error?) FormError(error),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Semantics(
                toggled: prayer.saved,
                child: OutlinedButton.icon(
                  onPressed: busy ? null : _keep,
                  icon: Icon(
                    prayer.saved ? Icons.bookmark : Icons.bookmark_border,
                    size: 18,
                  ),
                  label: Text(
                    prayer.saved ? 'En mi lista' : 'Guardar en mi lista',
                  ),
                ),
              ),
              if (!prayer.own && !_flagged)
                ConfirmButton(
                  label: 'Pedir revisión',
                  message:
                      'Úsalo si nombra a alguien o cuenta algo que no debería '
                      'estar aquí. Un pastor la leerá de nuevo. Quien la '
                      'escribió no sabrá que fuiste tú.',
                  confirmLabel: 'Sí, pedir revisión',
                  onConfirm: _flag,
                ),
            ],
          ),
          if (_flagged)
            Semantics(
              liveRegion: true,
              child: const Text('Gracias. Un pastor la leerá de nuevo.'),
            ),
        ],
      ),
    );
  }
}
