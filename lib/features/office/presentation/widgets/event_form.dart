import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/hour_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/office_event.dart';

/// Corrects an event that already exists.
class EventForm extends StatefulWidget {
  const EventForm({super.key, required this.details, required this.onSave});

  final EventDetails details;
  final Future<void> Function(EventDetails details) onSave;

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> with Attempt {
  static const _ahead = 730;

  late final _title = TextEditingController(text: widget.details.title);
  late final _place = TextEditingController(text: widget.details.place);
  late final _description = TextEditingController(
    text: widget.details.description,
  );
  late final _capacity = TextEditingController(
    text: widget.details.capacity?.toString(),
  );
  late DateTime _day = _dayOf(widget.details.startsAt);
  late DateTime _lastDay = _dayOf(widget.details.endsAt);
  late String _starts = _hourOf(widget.details.startsAt);
  late String _ends = _hourOf(widget.details.endsAt);
  late bool _forCommunity = widget.details.forCommunity;
  late bool _signUp = widget.details.signUp;

  static DateTime _dayOf(String local) =>
      DateTime.parse(local.substring(0, 10));
  static String _hourOf(String local) => local.substring(11, 16);

  @override
  void dispose() {
    for (final field in [_title, _place, _description, _capacity]) {
      field.dispose();
    }
    super.dispose();
  }

  static String? _filled(TextEditingController field) =>
      switch (field.text.trim()) {
        '' => null,
        final text => text,
      };

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final seats = _filled(_capacity);
    final capacity = seats == null ? null : int.tryParse(seats);
    if (_signUp && seats != null && capacity == null) {
      return setState(() => error = 'Escribe los cupos con números.');
    }
    await attempt(() async {
      try {
        await widget.onSave(
          EventDetails(
            title: _title.text.trim(),
            description: _filled(_description),
            place: _filled(_place),
            startsAt: '${toIsoDay(_day)}T$_starts',
            endsAt: '${toIsoDay(_lastDay)}T$_ends',
            forCommunity: _forCommunity,
            signUp: _signUp,
            capacity: _signUp ? capacity : null,
          ),
        );
      } on AppFailure catch (failure) {
        if (failure.details.isEmpty) rethrow;
        // What is wrong with each field says more than the general message.
        throw AppFailure(
          status: failure.status,
          code: failure.code,
          message: failure.details.values.join(' '),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(label: 'Título', controller: _title, maxLength: 100),
      DateField(
        label: 'Día',
        value: _day,
        daysAhead: _ahead,
        onChanged: (day) => setState(() {
          // It keeps lasting the same days.
          _lastDay = DateTime(
            day!.year,
            day.month,
            day.day + _lastDay.difference(_day).inDays,
          );
          _day = day;
        }),
      ),
      HourField(
        label: 'Empieza',
        question: 'Hora en que empieza',
        value: _starts,
        onChanged: (hour) => _starts = hour,
      ),
      HourField(
        label: 'Termina',
        question: 'Hora en que termina',
        value: _ends,
        onChanged: (hour) => _ends = hour,
      ),
      DateField(
        key: ValueKey(_day),
        label: 'Día en que termina',
        value: _lastDay,
        daysAhead: _ahead,
        help: 'Cámbialo solo si es otro día, como en un retiro.',
        onChanged: (day) => setState(() => _lastDay = day!),
      ),
      LabeledField(
        label: 'Lugar',
        controller: _place,
        maxLength: 120,
        help:
            'La sede o un sitio público. No escribas la dirección de una casa.',
      ),
      LabeledField(
        label: 'Descripción (opcional)',
        controller: _description,
        maxLength: 600,
        maxLines: 6,
      ),
      ChoiceField<bool>(
        label: 'Quién puede verlo',
        options: const {
          false: 'Cualquier persona',
          true: 'Solo la comunidad verificada',
        },
        value: _forCommunity,
        onChanged: (value) => setState(() => _forCommunity = value!),
      ),
      ChoiceField<bool>(
        label: 'Inscripción',
        options: const {
          false: 'No hace falta inscribirse',
          true: 'Las personas se inscriben',
        },
        value: _signUp,
        onChanged: (value) => setState(() => _signUp = value!),
      ),
      if (_signUp)
        LabeledField(
          label: 'Cupos (opcional)',
          controller: _capacity,
          maxLength: 4,
          keyboardType: TextInputType.number,
          help: 'Déjalo vacío si caben todos.',
        ),
      if (error case final error?) FormError(error),
      FilledButton(
        onPressed: busy ? null : _save,
        child: Text(busy ? 'Guardando…' : 'Guardar cambios'),
      ),
    ],
  );
}
