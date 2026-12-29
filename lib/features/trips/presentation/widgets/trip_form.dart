import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/hour_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/whats_app_group.dart';
import '../../../groups/presentation/widgets/form_buttons.dart';
import '../../domain/entities/trip.dart';
import '../providers/trips_providers.dart';

/// Without [trip] it offers another one. The event is chosen once: people asked
/// to go there.
class TripForm extends StatefulWidget {
  const TripForm({
    super.key,
    this.trip,
    this.events = const [],
    required this.onClose,
  });

  final Trip? trip;
  final List<Destination> events;
  final VoidCallback onClose;

  @override
  State<TripForm> createState() => _TripFormState();
}

class _TripFormState extends State<TripForm>
    with AutomaticKeepAliveClientMixin, Attempt {
  late final _trip = widget.trip;
  late final _sector = TextEditingController(text: _trip?.sector);
  late final _seats = TextEditingController(
    text: _trip == null ? '' : '${_trip.seats}',
  );
  late final _note = TextEditingController(text: _trip?.note);
  late final _meeting = TextEditingController(text: _trip?.inside?.meeting);
  late final _car = TextEditingController(text: _trip?.inside?.car);
  late final _phone = TextEditingController(text: _trip?.inside?.phone);
  late final _chat = TextEditingController(text: _trip?.inside?.chat);
  late DateTime? _day = _trip == null ? null : _dayOf(_trip.leavesAt);
  late String? _hour = _trip == null
      ? null
      : toChurchTime(_trip.leavesAt).toIso8601String().substring(11, 16);
  Destination? _event;

  static DateTime _dayOf(DateTime date) {
    final local = toChurchTime(date);
    return DateTime(local.year, local.month, local.day);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final each in [
      _sector,
      _seats,
      _note,
      _meeting,
      _car,
      _phone,
      _chat,
    ]) {
      each.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    final (trip, event, day, hour) = (_trip, _event, _day, _hour);
    final problem = trip == null && event == null
        ? 'Elige el encuentro.'
        : day == null || hour == null
        ? 'Elige el día y la hora de salida.'
        : null;
    if (problem != null || day == null) {
      setState(() => error = problem);
      return;
    }
    FocusScope.of(context).unfocus();
    final draft = TripDraft(
      sector: _sector.text,
      leavesAt: '${toIsoDay(day)}T$hour',
      seats: int.tryParse(_seats.text.trim()) ?? 0,
      note: _note.text,
      meeting: _meeting.text,
      car: _car.text,
      phone: _phone.text,
      chat: _chat.text.trim(),
    );
    final done = await attempt(
      () => changeTrips(
        context,
        (trips) => trip == null
            ? trips.publish(event!, draft)
            : trips.edit(trip, draft),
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
        if (_trip == null)
          ChoiceField<Destination>(
            label: 'Encuentro',
            value: _event,
            hint: 'Elige uno',
            options: {
              for (final each in widget.events)
                each:
                    '${each.title}. ${formatDay(each.startsAt)}, '
                    '${formatTime(each.startsAt)}',
            },
            onChanged: (event) => _choose(() {
              _event = event;
              if (event != null) _day = _dayOf(event.startsAt);
            }),
          ),
        DateField(
          // It is filled again with the day of another event.
          key: ValueKey(_event?.id),
          label: 'Día de salida',
          value: _day,
          daysAhead: 365,
          onChanged: (day) => _choose(() => _day = day),
        ),
        HourField(
          label: 'Hora de salida',
          question: 'Hora de salida',
          value: _hour,
          onChanged: (hour) => _choose(() => _hour = hour),
        ),
        LabeledField(
          label: 'Sector de donde sales',
          controller: _sector,
          maxLength: 80,
          help: 'El barrio o la zona. Lo ve toda la comunidad.',
        ),
        LabeledField(
          label: 'Cupos',
          controller: _seats,
          maxLength: 1,
          keyboardType: TextInputType.number,
          help: 'Uno por cinturón, sin contarte a ti.',
        ),
        LabeledField(
          label: 'Nota (opcional)',
          controller: _note,
          maxLength: 200,
          maxLines: 4,
          help:
              'Por ejemplo, si también los traes de vuelta. La ve toda la '
              'comunidad.',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            'Solo para quienes confirmes',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        LabeledField(
          label: 'Punto de encuentro',
          controller: _meeting,
          maxLength: 200,
          help:
              'Un lugar público, como una portería o una estación. No escribas '
              'la dirección de una casa.',
        ),
        LabeledField(
          label: 'Cómo es el carro',
          controller: _car,
          maxLength: 80,
          help: 'Marca, color y placa, para que lo reconozcan.',
        ),
        LabeledField(
          label: 'Tu teléfono (opcional)',
          controller: _phone,
          maxLength: 20,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          help: 'Se borra al terminar el viaje.',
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
          label: _trip == null ? 'Publicar' : 'Guardar cambios',
          busy: busy,
          onSend: _send,
          onBack: widget.onClose,
        ),
      ],
    );
  }
}
