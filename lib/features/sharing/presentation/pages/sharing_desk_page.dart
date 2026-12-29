import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/sharing.dart';
import '../../domain/repositories/sharing_repository.dart';
import '../providers/sharing_providers.dart';
import '../widgets/asked_need_tile.dart';
import '../widgets/sharing_block.dart';

class SharingDeskPage extends StatelessWidget {
  const SharingDeskPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.sharing.label,
    allowed: OfficeWork.sharing.isFor,
    builder: (_) => const _Desk(),
  );
}

const _yours = 'Es tuyo. Lo atiende otra persona de la oficina.';

class _Desk extends ConsumerWidget {
  const _Desk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(sharingDeskProvider);
    void again() => ref.invalidate(sharingDeskProvider);
    return SubPage(
      title: OfficeWork.sharing.label,
      description:
          'No le digas a quien donó quién lo recibió, ni al revés. Queda '
          'registro cada vez que abres esta lista.',
      onRefresh: () async => again(),
      children: switch (reading.value) {
        final desk? => _lists(desk),
        null when reading.hasError && !reading.isLoading => [
          ErrorNotice(error: reading.error!, onRetry: again),
        ],
        null => const [LoadingNotice()],
      },
    );
  }

  List<Widget> _lists(SharingDesk desk) {
    final waiting = desk.gifts.where((each) => each.state == GiftState.waiting);
    final published = [
      ...desk.gifts.where((each) => each.state != GiftState.waiting),
    ];
    List<Widget> list(String title, String empty, List<Widget> items) => [
      SectionTitle(title),
      if (items.isEmpty) Text(empty) else Panel(children: items),
      const SizedBox(height: 28),
    ];
    return [
      if (desk.problems.isNotEmpty)
        ...list('Préstamos con problemas', '', [
          for (final each in desk.problems)
            _Problem(key: ValueKey(each.id), problem: each),
        ]),
      ...list('Por publicar', 'No hay nada por leer.', [
        for (final each in waiting)
          _Offer(
            key: ValueKey((each.id, each.version)),
            title: each.title,
            mine: each.mine,
            facts: [
              'Lo dona ${each.giver}',
              each.details,
              describeMedicine(each),
            ],
            publish: (sharing) => sharing.publishGift(each),
            refuse: (sharing, reason) => sharing.returnGift(each, reason),
          ),
        for (final each in desk.things)
          _Offer(
            key: ValueKey((each.id, each.version)),
            title: each.title,
            mine: each.mine,
            facts: [
              'Lo presta ${each.owner}',
              each.details,
              'Condiciones: ${each.conditions}',
            ],
            publish: (sharing) => sharing.publishThing(each),
            refuse: (sharing, reason) => sharing.returnThing(each, reason),
          ),
      ]),
      ...list('Personas que piden ayuda', 'Nadie está esperando.', [
        for (final each in desk.needs)
          AskedNeedTile(
            key: ValueKey((each.id, each.version)),
            need: each,
            gifts: published,
          ),
      ]),
      if (!desk.medicinesChecked)
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            'Nadie puede revisar medicinas todavía, así que no se puede '
            'entregar ninguna. Un pastor autoriza a una persona del área de la '
            'salud en «Tareas delicadas».',
          ),
        ),
      ...list('Donaciones publicadas', 'No hay donaciones publicadas.', [
        for (final each in published)
          _Published(key: ValueKey((each.id, each.version)), gift: each),
      ]),
    ];
  }
}

String? describeMedicine(OfferedGift gift) => switch (gift.expiresOn) {
  null => null,
  final day =>
    'Medicina. Vence el ${formatDate(day)}. '
        '${gift.prescription ? 'Exige fórmula médica. ' : ''}'
        'La comunidad no la ve.',
};

class _Offer extends StatelessWidget {
  const _Offer({
    super.key,
    required this.title,
    required this.mine,
    required this.facts,
    required this.publish,
    required this.refuse,
  });

  final String title;
  final bool mine;
  final List<String?> facts;
  final Future<void> Function(SharingRepository sharing) publish;
  final Future<void> Function(SharingRepository sharing, String reason) refuse;

  @override
  Widget build(BuildContext context) => SharingBlock(
    title: title,
    facts: [...facts, if (mine) _yours],
    actions: [
      if (!mine) ...[
        ActionButton(
          label: 'Publicar',
          style: goStyle(),
          onPressed: () => changeSharing(context, publish),
        ),
        _Refuse(refuse: refuse),
      ],
    ],
  );
}

class _Refuse extends StatelessWidget {
  const _Refuse({required this.refuse});

  final Future<void> Function(SharingRepository sharing, String reason) refuse;

  @override
  Widget build(BuildContext context) => TextAction(
    label: 'No recibir',
    field: 'Por qué no se recibe',
    help: 'Lo lee quien lo ofreció.',
    maxLength: 500,
    send: 'Enviar',
    onSend: (reason) =>
        changeSharing(context, (sharing) => refuse(sharing, reason)),
  );
}

class _Published extends StatelessWidget {
  const _Published({super.key, required this.gift});

  final OfferedGift gift;

  @override
  Widget build(BuildContext context) {
    final medicine = gift.expiresOn != null;
    final assigned = gift.state == GiftState.assigned;
    return SharingBlock(
      title: gift.title,
      standing:
          '${assigned ? 'Ya tiene a quién entregarse' : 'Disponible'}. '
          '${switch (gift) {
            OfferedGift(atChurch: false) => 'Todavía no llega a la iglesia.',
            OfferedGift(checked: false) when medicine => 'Falta que la revise la persona del área de la salud.',
            _ => 'Está en la iglesia.',
          }}',
      facts: ['Lo dona ${gift.giver}', gift.details, describeMedicine(gift)],
      actions: [
        if (!gift.atChurch)
          ConfirmButton(
            label: 'Ya llegó a la iglesia',
            message: medicine
                ? 'Avisamos a la persona del área de la salud para que la '
                      'revise.'
                : 'Si ya tiene a quién entregarse, le avisamos que puede '
                      'recogerlo.',
            confirmLabel: 'Sí, ya llegó',
            onConfirm: () =>
                changeSharing(context, (sharing) => sharing.arrived(gift)),
          ),
        if (!gift.mine)
          _Refuse(
            refuse: (sharing, reason) => sharing.returnGift(gift, reason),
          ),
      ],
    );
  }
}

class _Problem extends StatefulWidget {
  const _Problem({super.key, required this.problem});

  final LoanProblem problem;

  @override
  State<_Problem> createState() => _ProblemState();
}

class _ProblemState extends State<_Problem> {
  bool _ended = false;

  @override
  Widget build(BuildContext context) {
    final problem = widget.problem;
    final LoanProblem(:owner, :borrower) = problem;
    return SharingBlock(
      title: problem.title,
      facts: [
        'Es de $owner y lo pidió $borrower',
        '«${problem.text}»',
        'Lo contó ${problem.fromOwner ? owner : borrower}',
      ],
      actions: [
        TextAction(
          label: 'Escribir qué acordaron',
          before: problem.out
              ? CheckField(
                  label: 'El préstamo termina aquí',
                  help: 'Márcalo si nada más debe devolverse.',
                  value: _ended,
                  onChanged: (checked) => setState(() => _ended = checked),
                )
              : null,
          field: 'Qué acordaron',
          help: 'Lo leen las dos personas.',
          maxLength: 500,
          send: 'Guardar y cerrar',
          onSend: (outcome) => changeSharing(
            context,
            (sharing) => sharing.review(problem, outcome, ended: _ended),
          ),
        ),
      ],
    );
  }
}
