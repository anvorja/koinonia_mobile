import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/newcomer.dart';
import '../providers/newcomers_providers.dart';

class NewcomerTile extends StatelessWidget {
  const NewcomerTile({
    super.key,
    required this.person,
    required this.team,
    this.accompanies = true,
  });

  final Newcomer person;
  final List<Companion> team;
  final bool accompanies;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Newcomer(:name, :reach, :mine, :waiting) = person;
    final asked =
        '${person.guest ? 'Nos visitó' : 'Lo pidió'} el '
        '${formatDate(person.createdAt)}.';
    final spoke = switch (person.contactedAt) {
      final at? => ' Hablaron el ${formatDate(at)}',
      null when !waiting => ' Todavía no han hablado',
      null => '',
    };
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(name, style: theme.textTheme.titleMedium),
          if (!waiting && !mine)
            Text(
              'Acompaña ${person.companion ?? 'alguien del equipo'}',
              style: theme.textTheme.labelLarge,
            ),
          Text(
            'Prefiere: ${reach.channel.label}'
            '${reach.phone == null ? '' : ', ${reach.phone}'}',
          ),
          if (reach.interests.isNotEmpty) Text('Le interesa: ${reach.wishes}'),
          if (person.message case final message?) Text('«$message»'),
          if (person.nextStep case final step?) Text('Próximo paso: $step'),
          Text(
            '$asked$spoke',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (waiting && accompanies)
            ActionButton(
              label: 'Yo le acompaño',
              onPressed: () => changeNewcomers(
                context,
                (newcomers) => newcomers.give(person),
              ),
            ),
          if (reach.phone case final phone?)
            reach.channel == Channel.whatsApp
                ? OutsideButton(
                    label: 'Abrir WhatsApp',
                    link: 'https://wa.me/${phone.replaceFirst('+', '')}',
                  )
                : OutsideButton(
                    label: 'Llamar',
                    link: 'tel:$phone',
                    failure: 'No pudimos abrir el teléfono.',
                  ),
          if (mine)
            TextAction(
              label: 'Ya hablamos',
              field: 'Próximo paso (opcional)',
              help:
                  '${person.guest ? 'Para que lo recuerdes.' : 'Esa persona lo lee.'} '
                  'Por ejemplo: nos vemos el domingo a las 9:45 en la '
                  'entrada. No escribas nada privado.',
              send: 'Guardar',
              maxLength: 300,
              onSend: (step) => changeNewcomers(
                context,
                (newcomers) => newcomers.contacted(person, step),
              ),
            ),
          if (team.isNotEmpty) _ChooseCompanion(person: person, team: team),
          if (mine)
            ConfirmButton(
              label: 'Que siga otra persona',
              message:
                  '$name vuelve a la lista de espera y dejas de ver sus datos.',
              confirmLabel: 'Sí, que siga otra persona',
              onConfirm: () => changeNewcomers(
                context,
                (newcomers) => newcomers.release(person),
              ),
            ),
          if (mine || team.isNotEmpty)
            ConfirmButton(
              removes: true,
              label: 'Terminar',
              message:
                  'Borramos los datos de $name de esta lista. No se puede '
                  'deshacer.',
              confirmLabel: 'Sí, terminar',
              onConfirm: () => changeNewcomers(
                context,
                (newcomers) => newcomers.end(person),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChooseCompanion extends StatefulWidget {
  const _ChooseCompanion({required this.person, required this.team});

  final Newcomer person;
  final List<Companion> team;

  @override
  State<_ChooseCompanion> createState() => _ChooseCompanionState();
}

class _ChooseCompanionState extends State<_ChooseCompanion> with Attempt {
  bool _open = false;
  String? _chosen;

  void _close() => setState(() {
    _open = false;
    _chosen = error = null;
  });

  Future<void> _send() async {
    final done = await attempt(
      () => changeNewcomers(
        context,
        (newcomers) => newcomers.give(widget.person, companion: _chosen),
      ),
    );
    if (done && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return OutlinedButton(
        onPressed: () => setState(() => _open = true),
        child: const Text('Elegir quién acompaña'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceField<String>(
          label: 'Quién acompaña',
          hint: 'Elige a una persona',
          value: _chosen,
          options: {for (final each in widget.team) each.id: each.name},
          onChanged: (chosen) => setState(() {
            _chosen = chosen;
            error = null;
          }),
        ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              onPressed: busy || _chosen == null ? null : _send,
              child: Text(busy ? 'Guardando…' : 'Guardar'),
            ),
            OutlinedButton(
              onPressed: busy ? null : _close,
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}
