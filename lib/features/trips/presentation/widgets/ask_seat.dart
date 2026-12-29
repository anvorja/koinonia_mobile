import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../groups/presentation/widgets/form_buttons.dart';
import '../../domain/entities/trip.dart';
import '../providers/trips_providers.dart';

/// A button that opens the form.
class AskSeat extends StatefulWidget {
  const AskSeat(this.trip, {super.key});

  final Trip trip;

  @override
  State<AskSeat> createState() => _AskSeatState();
}

class _AskSeatState extends State<AskSeat> with Attempt {
  static const _most = 4;

  final _phone = TextEditingController();
  final _message = TextEditingController();
  int _places = 1;
  bool _writing = false;

  @override
  void dispose() {
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeTrips(
        context,
        (trips) => trips.ask(
          widget.trip.id,
          places: _places,
          phone: _phone.text,
          message: _message.text,
        ),
      ),
    );
    if (done && mounted) setState(() => _writing = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_writing) {
      return Semantics(
        label: 'Pedir cupo desde ${widget.trip.sector}',
        button: true,
        excludeSemantics: true,
        onTap: () => setState(() => _writing = true),
        child: OutlinedButton(
          onPressed: () => setState(() => _writing = true),
          child: const Text('Pedir cupo'),
        ),
      );
    }
    final spots = widget.trip.spots;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ChoiceField<int>(
          label: 'Cupos que necesitas',
          value: _places,
          options: {
            for (var count = 1; count <= spots && count <= _most; count++)
              count: '$count',
          },
          onChanged: (count) => setState(() => _places = count ?? 1),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Cuéntate a ti y a quienes van contigo, también a los niños.',
          ),
        ),
        LabeledField(
          label: 'Tu teléfono (opcional)',
          controller: _phone,
          maxLength: 20,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          help:
              'Lo ve solo quien conduce, y solo si te confirma. Se borra al '
              'terminar el viaje.',
        ),
        LabeledField(
          label: 'Mensaje para quien conduce (opcional)',
          controller: _message,
          maxLength: 200,
          maxLines: 4,
          help:
              'Por ejemplo, si llevas silla de ruedas o un coche de bebé. Verá '
              'tu nombre y este mensaje.',
        ),
        if (error case final error?) FormError(error),
        FormButtons(
          label: 'Enviar',
          busy: busy,
          onSend: _send,
          onBack: () => setState(() {
            _writing = false;
            error = null;
          }),
        ),
      ],
    );
  }
}
