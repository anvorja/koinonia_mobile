import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/emergency.dart';
import '../providers/emergency_providers.dart';
import 'form_buttons.dart';

/// Only if the person wants. Nobody in the community reads it.
class OwnAnswerBlock extends StatefulWidget {
  const OwnAnswerBlock({super.key, required this.emergency});

  final OpenEmergency emergency;

  @override
  State<OwnAnswerBlock> createState() => _OwnAnswerBlockState();
}

class _OwnAnswerBlockState extends State<OwnAnswerBlock> {
  /// Whether they are well, or null while nothing is being written.
  bool? _writing;

  @override
  Widget build(BuildContext context) {
    final OpenEmergency(:id, :answer, :coming) = widget.emergency;
    if (_writing case final well?) {
      return _AnswerForm(
        id: id,
        answer: answer,
        well: well,
        onClose: () => setState(() => _writing = null),
      );
    }
    final asked = answer != null && !answer.well;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          answer == null ? '¿Cómo estás?' : 'Tu respuesta',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (answer == null)
          const Text(
            'Es voluntario. Lo ven solo los pastores y las personas que ellos '
            'autorizan. La comunidad nunca ve quién pidió ayuda.',
          )
        else ...[
          Text(
            '${answer.well ? 'Estoy bien' : 'Necesito ayuda'}, '
            '${countPeople(answer.people)}',
          ),
          if (asked) Text(Need.describe(answer.needs)),
          if (answer.place case final place?) Text(place),
          if (answer.note case final note?) Text(note),
          if (asked)
            Text(
              answer.helped
                  ? 'Ya te ayudaron. Si necesitas algo más, cambia tu '
                        'respuesta.'
                  : coming
                  ? 'Ya hay personas que aceptaron ir a ayudarte.'
                  : 'La iglesia ya lo sabe. Te avisamos cuando alguien vaya.',
            ),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.go,
                foregroundColor: AppTheme.onGo,
              ),
              onPressed: () => setState(() => _writing = true),
              child: const Text('Estoy bien'),
            ),
            FilledButton(
              onPressed: () => setState(() => _writing = false),
              child: Text(asked ? 'Cambiar lo que necesito' : 'Necesito ayuda'),
            ),
          ],
        ),
        if (answer != null)
          ConfirmButton(
            removes: true,
            label: 'Borrar mi respuesta',
            message:
                'Borramos lo que escribiste. Si alguien iba a ayudarte, le '
                'avisamos que no vaya.',
            confirmLabel: 'Sí, borrarla',
            onConfirm: () =>
                changeEmergency(context, (repository) => repository.forget(id)),
          ),
      ],
    );
  }
}

class _AnswerForm extends StatefulWidget {
  const _AnswerForm({
    required this.id,
    required this.answer,
    required this.well,
    required this.onClose,
  });

  final String id;
  final OwnAnswer? answer;
  final bool well;
  final VoidCallback onClose;

  @override
  State<_AnswerForm> createState() => _AnswerFormState();
}

class _AnswerFormState extends State<_AnswerForm> with Attempt {
  late Set<Need> _needs = widget.answer?.needs ?? const {};
  late final _people = TextEditingController(
    text: '${widget.answer?.people ?? 1}',
  );
  late final _place = TextEditingController(text: widget.answer?.place);
  late final _note = TextEditingController(text: widget.answer?.note);

  @override
  void dispose() {
    _people.dispose();
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final well = widget.well;
    final done = await attempt(
      () => changeEmergency(
        context,
        (repository) => repository.answer(
          widget.id,
          OwnAnswer(
            needs: well ? const {} : _needs,
            // The server explains which numbers are possible.
            people: int.tryParse(_people.text.trim()) ?? 0,
            place: well ? null : _place.text,
            note: well ? null : _note.text,
          ),
        ),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        widget.well ? 'Estoy bien' : 'Necesito ayuda',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      if (!widget.well) ...[
        const FieldLabel('¿Qué necesitas?'),
        for (final each in Need.values)
          CheckField(
            label: each.label,
            value: _needs.contains(each),
            onChanged: (checked) => setState(() {
              _needs = checked ? {..._needs, each} : _needs.difference({each});
              error = null;
            }),
          ),
        const SizedBox(height: 16),
      ],
      LabeledField(
        label: '¿Cuántas personas están contigo?',
        help: 'Cuéntate a ti y a los menores que te acompañan.',
        controller: _people,
        keyboardType: TextInputType.number,
        maxLength: 2,
      ),
      if (!widget.well) ...[
        LabeledField(
          label: '¿Dónde estás?',
          help: 'Solo lo ve quien va a ayudarte y quien dirige.',
          controller: _place,
          maxLength: 200,
          maxLines: 3,
        ),
        LabeledField(
          label: 'Algo más (opcional)',
          help: 'No escribas diagnósticos.',
          controller: _note,
          maxLength: 300,
          maxLines: 4,
        ),
      ],
      FormButtons(
        label: 'Enviar',
        busy: busy,
        error: error,
        onSend: widget.well || _needs.isNotEmpty ? _send : null,
        onClose: widget.onClose,
      ),
    ],
  );
}
