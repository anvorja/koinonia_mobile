import 'package:flutter/material.dart';

import '../../../../core/widgets/choice_field.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/care.dart';
import '../providers/care_providers.dart';

/// For who was visited and for who went. Whom it is about never reads it.
class ReportIncident extends StatefulWidget {
  const ReportIncident({super.key, required this.caseId, required this.people});

  final String caseId;
  final List<CarePerson> people;

  @override
  State<ReportIncident> createState() => _ReportIncidentState();
}

class _ReportIncidentState extends State<ReportIncident> {
  static const _nobody = '';
  String _about = _nobody;

  Future<void> _send(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    await changeCare(
      context,
      (care) => care.report(
        widget.caseId,
        text,
        aboutId: _about == _nobody ? null : _about,
      ),
    );
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Gracias por contarlo. El equipo de protección ya recibió el aviso.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => TextAction(
    label: 'Contar que algo salió mal',
    message: 'Si estás en peligro, llama primero al 123.',
    before: ChoiceField<String>(
      label: '¿De quién se trata?',
      value: _about,
      options: {
        _nobody: 'Nadie en particular',
        for (final each in widget.people) each.id: each.name,
      },
      onChanged: (chosen) => setState(() => _about = chosen ?? _nobody),
    ),
    field: '¿Qué pasó?',
    help:
        'Lo leen solo los pastores y el equipo de protección, nunca la persona '
        'de quien se trata.',
    send: 'Enviar',
    onSend: _send,
  );
}
