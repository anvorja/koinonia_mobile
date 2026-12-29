import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/whats_app_group.dart';
import '../../../groups/presentation/widgets/form_buttons.dart';
import '../../domain/entities/volunteering.dart';
import '../providers/volunteers_providers.dart';

/// Without [service] it asks for people for another one. The ministry and the
/// kind of task are chosen once: people offered themselves for that.
class ServiceForm extends StatefulWidget {
  const ServiceForm({
    super.key,
    this.service,
    this.ministries = const [],
    required this.onClose,
  });

  final OrganizedService? service;
  final List<Ministry> ministries;
  final VoidCallback onClose;

  @override
  State<ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<ServiceForm>
    with AutomaticKeepAliveClientMixin, Attempt {
  late final _about = widget.service?.about;
  late final _title = TextEditingController(text: _about?.title);
  late final _tasks = TextEditingController(text: _about?.tasks);
  late final _needs = TextEditingController(text: _about?.needs);
  late final _schedule = TextEditingController(text: _about?.schedule);
  late final _place = TextEditingController(text: _about?.place);
  late final _capacity = TextEditingController(
    text: _about == null ? '' : '${_about.capacity}',
  );
  late final _chat = TextEditingController(text: _about?.chat);
  late DateTime? _until = _about?.until;
  late Ministry? _ministry = widget.ministries.length == 1
      ? widget.ministries.single
      : null;
  Risk? _risk;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final each in [
      _title,
      _tasks,
      _needs,
      _schedule,
      _place,
      _capacity,
      _chat,
    ]) {
      each.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    final service = widget.service;
    final (ministry, risk, until) = (_ministry, _risk, _until);
    final problem = service == null && ministry == null
        ? 'Elige el ministerio.'
        : service == null && risk == null
        ? 'Elige si es una tarea delicada.'
        : until == null
        ? 'Elige el último día para ofrecerse.'
        : null;
    if (problem != null || until == null) {
      setState(() => error = problem);
      return;
    }
    FocusScope.of(context).unfocus();
    final draft = ServiceDraft(
      title: _title.text,
      tasks: _tasks.text,
      needs: _needs.text,
      schedule: _schedule.text,
      place: _place.text,
      capacity: int.tryParse(_capacity.text.trim()) ?? 0,
      until: until,
      chat: _chat.text.trim(),
    );
    final done = await attempt(
      () => changeVolunteers(
        context,
        (volunteers) => service == null
            ? volunteers.publish(ministry!, risk!, draft)
            : volunteers.edit(service, draft),
      ),
    );
    if (done && mounted) widget.onClose();
  }

  void _choose(VoidCallback change) => setState(() {
    change();
    error = null;
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.service == null) ...[
          ChoiceField<Ministry>(
            label: 'Ministerio',
            value: _ministry,
            hint: 'Elige uno',
            options: {for (final each in widget.ministries) each: each.name},
            onChanged: (ministry) => _choose(() => _ministry = ministry),
          ),
          ChoiceField<Risk>(
            label: '¿Es una tarea delicada?',
            value: _risk,
            hint: 'Elige una',
            options: {for (final each in Risk.values) each: each.label},
            onChanged: (risk) => _choose(() => _risk = risk),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'Si lo es, solo aceptas a quien un pastor autorizó. No se puede '
              'cambiar después.',
            ),
          ),
        ],
        LabeledField(label: 'Título', controller: _title, maxLength: 80),
        LabeledField(
          label: 'Qué hay que hacer',
          controller: _tasks,
          maxLength: 600,
          maxLines: 6,
        ),
        LabeledField(
          label: 'Qué se necesita (opcional)',
          controller: _needs,
          maxLength: 300,
          maxLines: 5,
          help: 'Por ejemplo, saber tocar un instrumento.',
        ),
        LabeledField(
          label: 'Cuándo',
          controller: _schedule,
          maxLength: 120,
          help: 'Por ejemplo, domingos de 9 a 10 a. m.',
        ),
        LabeledField(
          label: 'Dónde',
          controller: _place,
          maxLength: 120,
          help:
              'La sede o un sitio público. No escribas la dirección de una '
              'casa.',
        ),
        LabeledField(
          label: 'Cupos',
          controller: _capacity,
          maxLength: 3,
          keyboardType: TextInputType.number,
        ),
        DateField(
          label: 'Último día para ofrecerse',
          value: _until,
          daysAhead: 365,
          onChanged: (day) => _choose(() => _until = day),
        ),
        LabeledField(
          label: 'Enlace del grupo de WhatsApp (opcional)',
          controller: _chat,
          maxLength: 300,
          keyboardType: TextInputType.url,
          capitalization: TextCapitalization.none,
          autocorrect: false,
          help: WhatsAppGroup.help,
        ),
        if (error case final error?) FormError(error),
        FormButtons(
          label: widget.service == null ? 'Publicar' : 'Guardar cambios',
          busy: busy,
          onSend: _send,
          onBack: widget.onClose,
        ),
      ],
    );
  }
}
