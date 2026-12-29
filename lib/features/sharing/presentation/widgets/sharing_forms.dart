import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/sharing.dart';
import '../providers/sharing_providers.dart';
import 'sharing_block.dart';

const _titleMax = 80;
const _textMax = 500;

class GiveForm extends StatefulWidget {
  const GiveForm({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<GiveForm> createState() => _GiveFormState();
}

class _GiveFormState extends State<GiveForm> with Attempt {
  final _title = TextEditingController();
  final _details = TextEditingController();
  bool _medicine = false;
  DateTime? _expiresOn;
  bool _prescription = false;
  bool _fit = false;

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeSharing(
        context,
        (sharing) => sharing.give(
          _title.text.trim(),
          _details.text.trim(),
          medicine: _medicine
              ? (expiresOn: _expiresOn, prescription: _prescription, fit: _fit)
              : null,
        ),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Qué donas',
        controller: _title,
        maxLength: _titleMax,
        help:
            'Por ejemplo, un coche de bebé. No recibimos dinero, armas, '
            'alcohol ni comida abierta o vencida.',
      ),
      LabeledField(
        label: 'Detalles (opcional)',
        controller: _details,
        maxLength: _textMax,
        maxLines: 5,
        help:
            'La talla, el tamaño o en qué estado está. Los pañales y las cosas '
            'de aseo deben estar cerrados.',
      ),
      CheckField(
        label: 'Es una medicina',
        value: _medicine,
        onChanged: (checked) => setState(() => _medicine = checked),
      ),
      if (_medicine) ...[
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'La comunidad no la ve. Una persona del área de la salud la revisa '
            'antes de entregarla.',
          ),
        ),
        DateField(
          label: 'Fecha de vencimiento',
          value: _expiresOn,
          daysAhead: 3650,
          help: 'La que dice el empaque.',
          onChanged: (day) => setState(() => _expiresOn = day),
        ),
        CheckField(
          label: 'Exige fórmula médica',
          help: 'Los antibióticos siempre la exigen.',
          value: _prescription,
          onChanged: (checked) => setState(() => _prescription = checked),
        ),
        CheckField(
          label:
              'Está cerrada y en su empaque, no es de control especial y no '
              'necesita nevera',
          value: _fit,
          onChanged: (checked) => setState(() => _fit = checked),
        ),
      ],
      const SizedBox(height: 8),
      const Text(
        'La oficina lo lee antes de publicarlo. Nadie más sabrá que lo diste '
        'tú.',
      ),
      const SizedBox(height: 16),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Donar',
        busy: busy,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}

class NeedForm extends StatefulWidget {
  const NeedForm({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<NeedForm> createState() => _NeedFormState();
}

class _NeedFormState extends State<NeedForm> with Attempt {
  final _what = TextEditingController();
  bool _medicine = false;

  @override
  void dispose() {
    _what.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeSharing(
        context,
        (sharing) => sharing.ask(_what.text.trim(), medicine: _medicine),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Qué necesitas',
        controller: _what,
        maxLength: _textMax,
        maxLines: 5,
        help:
            'Lo leen solo los pastores y la secretaría. No cuentes '
            'diagnósticos.',
      ),
      CheckField(
        label: 'Es una medicina',
        help:
            'Si exige fórmula, llevas tu fórmula médica vigente al recogerla. '
            'No guardamos copia. La iglesia no receta ni recomienda medicinas.',
        value: _medicine,
        onChanged: (checked) => setState(() => _medicine = checked),
      ),
      const Text('En una emergencia, llama primero al 123.'),
      const SizedBox(height: 16),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Pedir',
        busy: busy,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}

/// Offers something to lend, or corrects [thing].
class ThingForm extends StatefulWidget {
  const ThingForm({super.key, this.thing, required this.onClose});

  final OwnThing? thing;
  final VoidCallback onClose;

  @override
  State<ThingForm> createState() => _ThingFormState();
}

class _ThingFormState extends State<ThingForm> with Attempt {
  late final _title = TextEditingController(text: widget.thing?.title);
  late final _details = TextEditingController(text: widget.thing?.details);
  late final _conditions = TextEditingController(
    text: widget.thing?.conditions,
  );

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    _conditions.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeSharing(
        context,
        (sharing) => sharing.lend(
          _title.text.trim(),
          _details.text.trim(),
          _conditions.text.trim(),
          thing: widget.thing,
        ),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Qué prestas',
        controller: _title,
        maxLength: _titleMax,
        help: 'Por ejemplo, un taladro o una carpa.',
      ),
      LabeledField(
        label: 'Detalles (opcional)',
        controller: _details,
        maxLength: _textMax,
        maxLines: 5,
      ),
      LabeledField(
        label: 'Tus condiciones',
        controller: _conditions,
        maxLength: _textMax,
        maxLines: 5,
        help:
            'Cómo cuidarlo y qué pides a cambio de prestarlo, sin dinero. No '
            'escribas tu dirección ni tu teléfono.',
      ),
      const Text(
        'La oficina lo lee antes de publicarlo. La comunidad verificada verá '
        'tu nombre.',
      ),
      const SizedBox(height: 16),
      if (error case final error?) FormError(error),
      FormButtons(
        label: widget.thing == null ? 'Prestar' : 'Guardar cambios',
        busy: busy,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}

class BorrowForm extends StatefulWidget {
  const BorrowForm({super.key, required this.thing, required this.onClose});

  final AvailableThing thing;
  final VoidCallback onClose;

  @override
  State<BorrowForm> createState() => _BorrowFormState();
}

class _BorrowFormState extends State<BorrowForm> with Attempt {
  final _message = TextEditingController();
  final _phone = TextEditingController();
  DateTime? _first;
  DateTime? _last;

  @override
  void dispose() {
    _message.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send(DateTime first, DateTime last) async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeSharing(
        context,
        (sharing) => sharing.borrow(
          widget.thing.id,
          first,
          last,
          _message.text.trim(),
          _phone.text.trim(),
        ),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final (first, last) = (_first, _last);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DateField(
          label: 'Desde',
          value: first,
          daysAhead: 90,
          onChanged: (day) => setState(() {
            _first = day;
            error = null;
          }),
        ),
        DateField(
          label: 'Hasta',
          value: last,
          daysAhead: 120,
          help: 'Máximo 30 días.',
          onChanged: (day) => setState(() {
            _last = day;
            error = null;
          }),
        ),
        LabeledField(
          label: 'Mensaje (opcional)',
          controller: _message,
          maxLength: _textMax,
          maxLines: 5,
          help: 'Lo lee solo el dueño.',
        ),
        PhoneField(
          controller: _phone,
          help: 'Lo ve solo el dueño, y hasta la devolución.',
        ),
        if (error case final error?) FormError(error),
        FormButtons(
          label: 'Pedir',
          busy: busy,
          onSend: first == null || last == null
              ? null
              : () => _send(first, last),
          onClose: widget.onClose,
        ),
      ],
    );
  }
}

class AcceptForm extends StatefulWidget {
  const AcceptForm({super.key, required this.loan, required this.onClose});

  final Loan loan;
  final VoidCallback onClose;

  @override
  State<AcceptForm> createState() => _AcceptFormState();
}

class _AcceptFormState extends State<AcceptForm> with Attempt {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeSharing(
        context,
        (sharing) => sharing.answerLoan(
          widget.loan.id,
          accepted: true,
          phone: _phone.text.trim(),
        ),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PhoneField(
        controller: _phone,
        help:
            'Para acordar la entrega. Lo ve solo ${widget.loan.other}, y hasta '
            'la devolución.',
      ),
      const Text('Nadie más podrá pedirlo para esos días.'),
      const SizedBox(height: 16),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Aceptar el préstamo',
        busy: busy,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}

class PhoneField extends StatelessWidget {
  const PhoneField({super.key, required this.controller, required this.help});

  final TextEditingController controller;
  final String help;

  @override
  Widget build(BuildContext context) => LabeledField(
    label: 'Tu teléfono (opcional)',
    controller: controller,
    help: help,
    maxLength: 20,
    keyboardType: TextInputType.phone,
    capitalization: TextCapitalization.none,
    autocorrect: false,
    autofillHints: const [AutofillHints.telephoneNumber],
  );
}
