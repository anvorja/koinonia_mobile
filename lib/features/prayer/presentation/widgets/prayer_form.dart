import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/prayer.dart';
import '../providers/prayer_providers.dart';

/// Without [prayer] it writes another one.
class PrayerForm extends ConsumerStatefulWidget {
  const PrayerForm({super.key, this.prayer, required this.onClose});

  final OwnPrayer? prayer;
  final VoidCallback onClose;

  @override
  ConsumerState<PrayerForm> createState() => _PrayerFormState();
}

class _PrayerFormState extends ConsumerState<PrayerForm>
    with AutomaticKeepAliveClientMixin, Attempt {
  late final _text = TextEditingController(text: widget.prayer?.about.text);
  late final _thanks = TextEditingController(text: widget.prayer?.about.thanks);
  late Audience? _audience = widget.prayer?.about.audience;
  late bool _anonymous = widget.prayer?.about.anonymous ?? false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _text.dispose();
    _thanks.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final audience = _audience;
    if (audience == null) {
      setState(() => error = 'Elige quién puede leerla.');
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => ref
          .read(prayerRepositoryProvider)
          .save(
            PrayerDraft(
              audience: audience,
              anonymous: _anonymous,
              text: _text.text,
              thanks: _thanks.text,
            ),
            before: widget.prayer,
          ),
    );
    if (!done) return;
    container
      ..invalidate(ownPrayersProvider)
      ..invalidate(prayerBoardProvider);
    if (mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final member =
        ref.watch(authControllerProvider).value?.communityAccess == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceField<Audience>(
          label: '¿Quién puede leerla?',
          value: _audience,
          options: {
            for (final each in Audience.values)
              if (each != Audience.community || member || each == _audience)
                each: each.label,
          },
          onChanged: (chosen) => setState(() {
            _audience = chosen;
            error = null;
          }),
        ),
        if (_audience case final audience?)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(
              audience.help,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        LabeledField(
          label: 'Tu petición',
          controller: _text,
          maxLength: 600,
          maxLines: 8,
        ),
        if (widget.prayer != null)
          LabeledField(
            label: 'Agradecimiento (opcional)',
            controller: _thanks,
            maxLength: 600,
            maxLines: 6,
          ),
        if (_audience != null && _audience != Audience.onlyMe)
          CheckField(
            label: 'No mostrar mi nombre',
            help:
                'Nadie lo verá, tampoco los pastores. El sistema guarda que '
                'es tuya para que puedas cambiarla o borrarla.',
            value: _anonymous,
            onChanged: (value) => setState(() => _anonymous = value),
          ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              onPressed: busy ? null : _save,
              child: Text(busy ? 'Guardando…' : 'Guardar'),
            ),
            OutlinedButton(
              onPressed: busy ? null : widget.onClose,
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}
