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
  late String? _groupId = widget.prayer?.about.groupId;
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
              groupId: _groupId,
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
    final groups = ref.watch(prayerGroupsProvider).value ?? const [];
    // One list says both who reads it and, if it is a group, which one.
    final options = <(Audience, String?), String>{
      for (final each in [Audience.onlyMe, Audience.pastors])
        (each, null): each.label,
      for (final group in groups)
        (Audience.group, group.id): '${Audience.group.label}: ${group.name}',
      if (member || _audience == Audience.community)
        (Audience.community, null): Audience.community.label,
    };
    final chosen = switch (_audience) {
      final audience? => (audience, _groupId),
      null => null,
    };
    // They left that group: it stays named until they choose something else.
    if (chosen != null) options.putIfAbsent(chosen, () => chosen.$1.label);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceField<(Audience, String?)>(
          label: '¿Quién puede leerla?',
          value: chosen,
          options: options,
          onChanged: (chosen) => setState(() {
            _audience = chosen?.$1;
            _groupId = chosen?.$2;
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
