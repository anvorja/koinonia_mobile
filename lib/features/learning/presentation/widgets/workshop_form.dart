import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/hour_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../emergency/presentation/widgets/form_buttons.dart';
import '../../domain/entities/learning.dart';
import '../providers/learning_providers.dart';

class WorkshopForm extends StatefulWidget {
  const WorkshopForm({
    super.key,
    this.workshop,
    required this.mayTeachMinors,
    required this.onClose,
  });

  /// To correct it.
  final Workshop? workshop;
  final bool mayTeachMinors;
  final VoidCallback onClose;

  @override
  State<WorkshopForm> createState() => _WorkshopFormState();
}

class _WorkshopFormState extends State<WorkshopForm> with Attempt {
  late final _known = widget.workshop?.details;
  late final _title = TextEditingController(text: _known?.title);
  late final _about = TextEditingController(text: _known?.about);
  late final _place = TextEditingController(text: _known?.place);
  late final _capacity = TextEditingController(
    text: '${_known?.capacity ?? 15}',
  );
  late DateTime? _day = _dayOf(_known?.startsAt);
  late DateTime? _lastDay = _dayOf(_known?.endsAt);
  late String? _from = _known?.startsAt.substring(11, 16);
  late String? _until = _known?.endsAt.substring(11, 16);
  late bool _minors = _known?.minors ?? false;

  static DateTime? _dayOf(String? moment) =>
      moment == null ? null : DateTime.parse(moment.substring(0, 10));

  @override
  void dispose() {
    _title.dispose();
    _about.dispose();
    _place.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final (day, from, until) = (_day, _from, _until);
    if (day == null || from == null || until == null) {
      setState(() => error = 'Elige el día y las dos horas.');
      return;
    }
    final details = WorkshopDetails(
      title: _title.text,
      about: _about.text,
      place: _place.text,
      startsAt: '${toIsoDay(day)}T$from',
      endsAt: '${toIsoDay(_lastDay ?? day)}T$until',
      capacity: int.tryParse(_capacity.text) ?? 0,
      minors: _minors,
    );
    final done = await attempt(
      () => changeLearning(
        context,
        (learning) => learning.saveWorkshop(details, known: widget.workshop),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(label: 'Qué enseñas', controller: _title, maxLength: 100),
      LabeledField(
        label: 'De qué se trata',
        help:
            'Qué van a aprender y qué deben llevar. Todo es gratis: aquí no se '
            'cobra ni se vende.',
        controller: _about,
        maxLength: 1000,
        maxLines: 6,
      ),
      LabeledField(
        label: 'Lugar',
        help: 'La iglesia o un lugar público, no una casa.',
        controller: _place,
        maxLength: 120,
      ),
      DateField(
        label: 'Día',
        value: _day,
        daysAhead: 365,
        onChanged: (day) => setState(() => _day = day),
      ),
      HourField(
        label: 'Hora en que empieza',
        question: 'Hora en que empieza',
        value: _from,
        onChanged: (time) => setState(() => _from = time),
      ),
      HourField(
        label: 'Hora en que termina',
        question: 'Hora en que termina',
        value: _until,
        onChanged: (time) => setState(() => _until = time),
      ),
      DateField(
        label: 'Último día (opcional)',
        help: 'Solo si dura varios días.',
        value: _lastDay,
        daysAhead: 485,
        optional: true,
        onChanged: (day) => setState(() => _lastDay = day),
      ),
      LabeledField(
        label: 'Cupos',
        controller: _capacity,
        maxLength: 3,
        keyboardType: TextInputType.number,
      ),
      if (widget.mayTeachMinors || _minors)
        CheckField(
          label: 'También pueden ir menores de edad',
          help: 'Los inscribe el adulto que los representa.',
          value: _minors,
          onChanged: (checked) => setState(() => _minors = checked),
        )
      else
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Es para adultos. Para enseñar a menores, un pastor debe '
            'autorizarte antes.',
          ),
        ),
      FormButtons(
        label: 'Enviar a la oficina',
        busy: busy,
        error: error,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
