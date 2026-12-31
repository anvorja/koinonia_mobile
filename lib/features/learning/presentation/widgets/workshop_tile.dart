import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock, goStyle;
import '../../domain/entities/learning.dart';
import '../providers/learning_providers.dart';
import 'guest_list.dart';
import 'learning_words.dart';
import 'report_button.dart';
import 'workshop_form.dart';

class WorkshopTile extends StatefulWidget {
  const WorkshopTile({
    super.key,
    required this.workshop,
    required this.minors,
    required this.mayTeachMinors,
    this.watched = false,
  });

  final Workshop workshop;

  /// Those the reader represents.
  final List<Ward> minors;
  final bool mayTeachMinors;

  /// The reader only looks.
  final bool watched;

  @override
  State<WorkshopTile> createState() => _WorkshopTileState();
}

class _WorkshopTileState extends State<WorkshopTile> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final workshop = widget.workshop;
    final Workshop(:details, :mine, :status, :answer) = workshop;
    if (_editing) {
      return Padding(
        padding: AppTheme.blockPadding,
        child: WorkshopForm(
          workshop: workshop,
          mayTeachMinors: widget.mayTeachMinors,
          onClose: () {
            if (mounted) setState(() => _editing = false);
          },
        ),
      );
    }
    return SharingBlock(
      title: details.title,
      standing: sayWhen(details),
      facts: [
        details.place,
        '${mine ? 'Lo enseñas tú' : 'Lo enseña ${workshop.host}'}. '
            '${details.minors ? 'También para menores.' : 'Para adultos.'}',
        details.about,
        switch (status) {
          Review.published => workshop.places,
          Review.cancelled => 'Se canceló. Motivo: $answer',
          Review.waiting => 'La oficina lo está revisando.',
          Review.rejected => 'No se publicó. Motivo: $answer',
        },
      ],
      actions: mine ? _teaching(context) : _going(context),
    );
  }

  List<Widget> _teaching(BuildContext context) {
    final workshop = widget.workshop;
    final waiting = workshop.status == Review.waiting;
    return [
      if (workshop.status == Review.published)
        GuestList(workshopId: workshop.id),
      if (waiting || workshop.status == Review.rejected)
        OutlinedButton(
          onPressed: () => setState(() => _editing = true),
          child: const Text('Corregir'),
        ),
      if (waiting || workshop.open)
        TextAction(
          removes: true,
          label: 'Cancelar el taller',
          field: 'Por qué lo cancelas',
          help: 'Lo leen quienes se inscribieron.',
          maxLength: 300,
          send: 'Cancelarlo',
          onSend: (reason) => changeLearning(
            context,
            (learning) => learning.cancelWorkshop(workshop, reason),
          ),
        ),
    ];
  }

  List<Widget> _going(BuildContext context) {
    final workshop = widget.workshop;
    final Workshop(:id, :seats) = workshop;
    final open = workshop.open && !widget.watched;
    final going = {for (final each in seats) each.minorId};
    return [
      for (final seat in seats) _OwnSeat(workshop: workshop, seat: seat),
      if (open && !going.contains(null))
        ActionButton(
          label: workshop.free > 0
              ? 'Inscribirme'
              : 'Entrar a la lista de espera',
          style: goStyle(),
          onPressed: () =>
              changeLearning(context, (learning) => learning.signUp(id)),
        ),
      if (open && workshop.minorsNow)
        for (final minor in widget.minors)
          if (!going.contains(minor.id))
            ActionButton(
              label: 'Inscribir a ${minor.name}',
              onPressed: () => changeLearning(
                context,
                (learning) => learning.signUp(id, minorId: minor.id),
              ),
            ),
      ReportButton(accountId: workshop.hostId, name: workshop.host),
      if (widget.watched && workshop.status == Review.published)
        TextAction(
          removes: true,
          label: 'Quitar',
          field: 'Por qué lo quitas',
          help: 'Lo leen ${workshop.host} y los inscritos.',
          maxLength: 300,
          send: 'Quitar',
          onSend: (reason) => changeLearning(
            context,
            (learning) => learning.takeDownWorkshop(id, reason),
          ),
        ),
    ];
  }
}

class _OwnSeat extends StatelessWidget {
  const _OwnSeat({required this.workshop, required this.seat});

  final Workshop workshop;
  final Seat seat;

  @override
  Widget build(BuildContext context) {
    final who = seat.minorId == null ? null : seat.minorName ?? 'El menor';
    final place = seat.waiting == 0
        ? null
        : 'en la lista de espera, en el puesto ${seat.waiting}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(switch ((who, place)) {
          (null, null) => 'Tienes tu cupo.',
          (null, final place?) => 'Estás $place.',
          (final who?, _) =>
            '$who está ${place ?? 'en la lista de inscritos'}.',
        }, style: Theme.of(context).textTheme.labelLarge),
        if (workshop.open)
          ConfirmButton(
            removes: true,
            label: who == null ? 'Ya no voy' : '$who ya no va',
            message:
                'El cupo pasa a la primera persona de la lista de espera. Si '
                'cambias de idea, quedas de última en la lista.',
            confirmLabel: 'Sí, dejar el cupo',
            onConfirm: () => changeLearning(
              context,
              (learning) => learning.leave(workshop.id, seat.id),
            ),
          ),
      ],
    );
  }
}
