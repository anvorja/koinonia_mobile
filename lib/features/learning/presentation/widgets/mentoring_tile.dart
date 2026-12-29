import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock, goStyle;
import '../../domain/entities/learning.dart';
import '../providers/learning_providers.dart';
import 'report_button.dart';
import 'terms_form.dart';

class MentoringTile extends StatelessWidget {
  const MentoringTile({super.key, required this.mentoring});

  final Mentoring mentoring;

  @override
  Widget build(BuildContext context) {
    final Mentoring(:guiding, :other, :active) = mentoring;
    return SharingBlock(
      title: guiding ? 'Acompañas a $other' : 'Te acompaña $other',
      standing: _standing,
      facts: [
        if (mentoring.minor)
          'Es para ${mentoring.minorName ?? 'un menor de edad'}.'
              '${guiding ? ' Habla solo con $other, nunca con el menor.' : ''}',
        mentoring.topic,
        countWeeks(mentoring.weeks),
        if (mentoring.paused)
          'Está en pausa. No se reúnan hasta que la iglesia les diga que '
              'pueden seguir.',
      ],
      actions: [
        if (mentoring.phone case final phone?)
          OutsideButton(
            label: 'Llamar al $phone',
            link: 'tel:$phone',
            failure: 'No pudimos abrir el teléfono. Marca $phone.',
          ),
        if (mentoring.answers) _Answer(mentoring: mentoring),
        if (mentoring.open)
          ConfirmButton(
            removes: true,
            label: active
                ? 'Terminar la mentoría'
                : mentoring.answers
                ? 'No aceptar'
                : 'Retirar',
            message:
                '${active ? 'Dejan de ver los teléfonos y le avisamos' : 'Le avisamos'} '
                'a $other. No tienes que explicar por qué.',
            confirmLabel: active ? 'Sí, terminarla' : 'Sí',
            onConfirm: () => changeLearning(
              context,
              (learning) => learning.close(mentoring),
            ),
          ),
        ReportButton(accountId: mentoring.otherId, name: other),
      ],
    );
  }

  String get _standing {
    final Mentoring(:guiding, :other, :endsOn) = mentoring;
    return switch (mentoring.status) {
      MentoringState.active when endsOn != null =>
        'Hasta el ${formatDate(endsOn)}',
      MentoringState.active => 'En curso',
      MentoringState.asked when guiding => 'Espera tu respuesta',
      MentoringState.asked => 'Falta que $other responda',
      MentoringState.proposed when guiding =>
        'Falta que $other acepte lo que propusiste',
      MentoringState.proposed => 'Te propone este tema y este tiempo',
      MentoringState.ended => 'Terminó',
      MentoringState.declined => 'No se aceptó',
    };
  }
}

class _Answer extends StatefulWidget {
  const _Answer({required this.mentoring});

  final Mentoring mentoring;

  @override
  State<_Answer> createState() => _AnswerState();
}

class _AnswerState extends State<_Answer> {
  bool _changing = false;
  bool _sharesPhone = false;

  Future<void> _send(Terms terms) => changeLearning(
    context,
    (learning) => learning.answer(widget.mentoring, terms),
  );

  @override
  Widget build(BuildContext context) {
    final Mentoring(:topic, :weeks, :guiding) = widget.mentoring;
    if (_changing) {
      return TermsForm(
        topic: topic,
        weeks: weeks,
        label: 'Proponerlo',
        onSend: _send,
        onClose: () {
          if (mounted) setState(() => _changing = false);
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PhoneCheck(
          value: _sharesPhone,
          onChanged: (checked) => setState(() => _sharesPhone = checked),
        ),
        ActionButton(
          label: 'Aceptar',
          style: goStyle(),
          onPressed: () =>
              _send((topic: topic, weeks: weeks, sharesPhone: _sharesPhone)),
        ),
        if (guiding)
          OutlinedButton(
            onPressed: () => setState(() => _changing = true),
            child: const Text('Proponer otro tema u otro tiempo'),
          ),
      ],
    );
  }
}
