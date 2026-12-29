import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/sharing.dart';
import '../providers/sharing_providers.dart';
import '../sharing_labels.dart';
import 'sharing_block.dart';
import 'sharing_forms.dart';

class LoanTile extends StatefulWidget {
  const LoanTile({super.key, required this.loan, required this.lending});

  final Loan loan;

  /// The thing is of this person.
  final bool lending;

  @override
  State<LoanTile> createState() => _LoanTileState();
}

class _LoanTileState extends State<LoanTile> {
  bool _accepting = false;

  @override
  Widget build(BuildContext context) {
    final LoanTile(:loan, :lending) = widget;
    final Loan(:id, :other, :state, :out, :message, :phone, :days) = loan;
    final back = state == LoanState.lent;
    final started =
        toIsoDay(
          days.first,
        ).compareTo(toIsoDay(toChurchTime(DateTime.now()))) <=
        0;
    final asked = state == LoanState.asked;
    final accepted = state == LoanState.accepted;
    final told = loan.troubles.any((each) => each.mine && each.outcome == null);
    return SharingBlock(
      title: loan.title,
      standing: describeLoan(loan, lending: lending),
      facts: [
        lending ? 'Lo pidió $other' : 'Es de $other',
        describeDays(days),
        if (!lending) 'Condiciones: ${loan.conditions}',
        if (message != null) '«$message»',
        for (final each in loan.troubles) ...[
          '${each.mine ? 'Contaste' : '$other contó'}: ${each.text}',
          switch (each.outcome) {
            null => 'Un pastor va a hablar con ustedes dos.',
            final outcome => 'Qué acordaron: $outcome',
          },
        ],
      ],
      actions: [
        if (phone != null)
          OutsideButton(
            label: 'Llamar al $phone',
            link: 'tel:$phone',
            failure: 'No pudimos abrir el teléfono.',
          ),
        if (lending && asked)
          if (_accepting)
            AcceptForm(
              loan: loan,
              onClose: () {
                if (mounted) setState(() => _accepting = false);
              },
            )
          else ...[
            FilledButton(
              style: goStyle(),
              onPressed: () => setState(() => _accepting = true),
              child: const Text('Aceptar'),
            ),
            ConfirmButton(
              label: 'No, gracias',
              message: 'Le avisamos a $other que esta vez no se puede.',
              confirmLabel: 'Sí, rechazarlo',
              onConfirm: () => changeSharing(
                context,
                (sharing) => sharing.answerLoan(id, accepted: false),
              ),
            ),
          ],
        if (!loan.iSaid && (back || accepted && started))
          ConfirmButton(
            label: back ? 'Ya se devolvió' : 'Ya se entregó',
            message: back
                ? 'Cuando los dos lo confirmen, el préstamo termina.'
                : 'Cuando los dos lo confirmen, empieza el préstamo.',
            confirmLabel: back ? 'Sí, se devolvió' : 'Sí, se entregó',
            onConfirm: () => changeSharing(
              context,
              (sharing) => sharing.confirmLoan(id, back: back),
            ),
          ),
        if (!out && (accepted || asked && !lending))
          ConfirmButton(
            removes: true,
            label: 'Cancelar el préstamo',
            message: 'Le avisamos a $other y los días quedan libres.',
            confirmLabel: 'Sí, cancelar',
            onConfirm: () =>
                changeSharing(context, (sharing) => sharing.cancelLoan(id)),
          ),
        if ((out || state == LoanState.back) && !told)
          TextAction(
            label: 'Contar que algo salió mal',
            field: '¿Qué pasó?',
            help:
                'Lo leen $other y los pastores. Un pastor los ayuda a '
                'hablarlo.',
            maxLength: 500,
            send: 'Enviar',
            onSend: (text) => changeSharing(
              context,
              (sharing) => sharing.tellTrouble(id, text),
            ),
          ),
      ],
    );
  }
}
