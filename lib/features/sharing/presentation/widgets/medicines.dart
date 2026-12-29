import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/sharing.dart';
import '../providers/sharing_providers.dart';
import 'sharing_block.dart';

/// Only for who a pastor cleared.
class Medicines extends StatelessWidget {
  const Medicines({super.key, required this.waiting});

  final List<MedicineToCheck> waiting;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionTitle('Medicinas por revisar'),
      if (waiting.isEmpty)
        const Text(
          'Por ahora no hay. Te avisamos cuando llegue alguna a la iglesia.',
        )
      else
        Panel(
          children: [
            for (final each in waiting)
              _Medicine(key: ValueKey(each.id), medicine: each),
          ],
        ),
      const SizedBox(height: 28),
    ],
  );
}

class _Medicine extends StatefulWidget {
  const _Medicine({super.key, required this.medicine});

  final MedicineToCheck medicine;

  @override
  State<_Medicine> createState() => _MedicineState();
}

class _MedicineState extends State<_Medicine> {
  late bool _prescription = widget.medicine.prescription;

  @override
  Widget build(BuildContext context) {
    final MedicineToCheck(:id, :title, :details, :expiresOn, :prescription) =
        widget.medicine;
    return SharingBlock(
      title: title,
      facts: ['Vence el ${formatDate(expiresOn)}', details],
      actions: [
        CheckField(
          label: 'Exige fórmula médica',
          help: prescription
              ? 'Lo dijo quien la donó.'
              : 'Márcalo si es un antibiótico u otra que la exija.',
          value: _prescription,
          // Who gave it already said so, and nobody makes it easier to get.
          onChanged: (checked) =>
              setState(() => _prescription = checked || prescription),
        ),
        ActionButton(
          label: 'Está bien',
          style: goStyle(),
          onPressed: () => changeSharing(
            context,
            (sharing) =>
                sharing.approveMedicine(id, prescription: _prescription),
          ),
        ),
        TextAction(
          label: 'No se puede entregar',
          field: 'Por qué no se puede entregar',
          help: 'Lo lee quien la donó.',
          maxLength: 500,
          send: 'Enviar',
          onSend: (reason) => changeSharing(
            context,
            (sharing) => sharing.refuseMedicine(id, reason),
          ),
        ),
      ],
    );
  }
}
