import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'kit_picker.dart';
import 'lot_picker.dart';
import 'sharing_block.dart';

class Deliveries extends ConsumerStatefulWidget {
  const Deliveries({super.key, required this.lots, required this.health});

  final List<Lot> lots;
  final bool health;

  @override
  ConsumerState<Deliveries> createState() => _DeliveriesState();
}

class _DeliveriesState extends ConsumerState<Deliveries> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionTitle('Entregas hechas'),
      if (_writing)
        _DeliveryForm(
          lots: widget.lots,
          health: widget.health,
          onClose: () {
            if (mounted) setState(() => _writing = false);
          },
        )
      else
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            style: goStyle(),
            onPressed: () => setState(() => _writing = true),
            child: const Text('Nueva entrega'),
          ),
        ),
      const SizedBox(height: 16),
      AsyncSection<Delivery>(
        value: ref.watch(deliveriesProvider),
        empty: 'Todavía no hay entregas a instituciones ni jornadas.',
        onRetry: () => ref.invalidate(deliveriesProvider),
        builder: (deliveries) => Panel(
          children: [
            for (final each in deliveries)
              _Delivery(key: ValueKey(each.id), delivery: each),
          ],
        ),
      ),
      const SizedBox(height: 28),
    ],
  );
}

class _Delivery extends StatefulWidget {
  const _Delivery({super.key, required this.delivery});

  final Delivery delivery;

  @override
  State<_Delivery> createState() => _DeliveryState();
}

class _DeliveryState extends State<_Delivery> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final delivery = widget.delivery;
    return SharingBlock(
      title: delivery.destination,
      standing:
          '${delivery.outside ? 'Acta ${delivery.number}' : 'Dentro de la iglesia'}'
          ', ${formatDate(delivery.createdAt)}',
      facts: [
        if (_open) ...[
          if (delivery.outside)
            'Recibió ${delivery.recipient}, ${delivery.role}',
          'Entregó ${delivery.who}',
          for (final line in delivery.lines) line.supply.described,
          if (delivery.outside) 'Para imprimirla y firmarla, ábrela en la web.',
        ],
      ],
      actions: [
        OutlinedButton(
          onPressed: () => setState(() => _open = !_open),
          child: Text(_open ? 'Ocultar acta' : 'Ver acta'),
        ),
      ],
    );
  }
}

class _DeliveryForm extends StatefulWidget {
  const _DeliveryForm({
    required this.lots,
    required this.health,
    required this.onClose,
  });

  final List<Lot> lots;
  final bool health;
  final VoidCallback onClose;

  @override
  State<_DeliveryForm> createState() => _DeliveryFormState();
}

class _DeliveryFormState extends State<_DeliveryForm> with Attempt {
  final _institution = TextEditingController();
  final _recipient = TextEditingController();
  final _role = TextEditingController();
  final _purpose = TextEditingController();
  final _picked = Picked();
  bool _outside = true;

  @override
  void dispose() {
    _institution.dispose();
    _recipient.dispose();
    _role.dispose();
    _purpose.dispose();
    _picked.dispose();
    super.dispose();
  }

  /// A medicine for many is only for the health team, and never one with
  /// prescription.
  List<Lot> get _offered => [
    for (final lot in widget.lots)
      if (lot.canLeave &&
          (_outside ||
              lot.supply.category != Category.medicines ||
              widget.health && !lot.prescription))
        lot,
  ];

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final institution = _institution.text.trim();
    final recipient = _recipient.text.trim();
    final role = _role.text.trim();
    final purpose = _purpose.text.trim();
    final written = _outside ? [institution, recipient, role] : [purpose];
    if (written.any((text) => text.isEmpty)) {
      return setState(
        () => error = _outside
            ? 'Escribe la institución, el nombre y el cargo de quien recibe.'
            : 'Escribe para qué fue.',
      );
    }
    final wishes = _picked.among(_offered);
    if (wishes.isEmpty) return setState(() => error = nothingPicked);
    final done = await attempt(
      () => changeStore(
        context,
        (store) => _outside
            ? store.deliverToInstitution(institution, recipient, role, wishes)
            : store.deliverWithin(purpose, wishes),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ChoiceField<bool>(
        label: 'Para quién es',
        value: _outside,
        options: const {
          true: 'A una institución pública',
          false: 'Dentro de la iglesia',
        },
        onChanged: (outside) => setState(() {
          _outside = outside ?? _outside;
          error = null;
        }),
      ),
      if (_outside) ...[
        LabeledField(
          label: 'Institución',
          controller: _institution,
          maxLength: 120,
        ),
        LabeledField(
          label: 'Nombre de quien recibe',
          controller: _recipient,
          maxLength: 120,
          capitalization: TextCapitalization.words,
        ),
        LabeledField(
          label: 'Cargo de quien recibe',
          controller: _role,
          maxLength: 120,
          help:
              'El nombre, el cargo y la entidad quedan en el acta durante 5 '
              'años. Díselo a la persona.',
        ),
      ] else
        LabeledField(
          label: 'Para qué fue',
          controller: _purpose,
          maxLength: 120,
          help:
              'Por ejemplo, jornada del sábado. No escribas nombres de '
              'personas.',
        ),
      KitPicker(onPick: _picked.fill),
      LotPicker(lots: _offered, picked: _picked),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Registrar la entrega',
        busy: busy,
        onSend: _offered.isEmpty ? null : _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
