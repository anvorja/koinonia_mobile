import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../domain/entities/sharing.dart';
import '../providers/sharing_providers.dart';
import '../sharing_labels.dart';
import 'loan_tile.dart';
import 'sharing_block.dart';
import 'sharing_forms.dart';

/// Only what this person has: nobody needs a list of empty lists.
class OwnItems extends StatelessWidget {
  const OwnItems({super.key, required this.own});

  final OwnSharing own;

  @override
  Widget build(BuildContext context) {
    final lists = <(String, List<Widget>)>[
      (
        'Te piden prestado',
        [
          for (final loan in own.lent)
            LoanTile(key: ValueKey(loan.id), loan: loan, lending: true),
        ],
      ),
      (
        'Pediste prestado',
        [
          for (final loan in own.borrowed)
            LoanTile(key: ValueKey(loan.id), loan: loan, lending: false),
        ],
      ),
      (
        'Pediste a la iglesia',
        [
          for (final need in own.needs)
            _Need(key: ValueKey(need.id), need: need),
        ],
      ),
      (
        'Donaste',
        [
          for (final gift in own.gifts)
            _Gift(key: ValueKey(gift.id), gift: gift),
        ],
      ),
      (
        'Prestas',
        [
          for (final thing in own.things)
            if (thing.state != ThingState.withdrawn)
              _Thing(key: ValueKey((thing.id, thing.version)), thing: thing),
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (title, items) in lists)
          if (items.isNotEmpty) ...[
            SectionTitle(title),
            Panel(children: items),
            const SizedBox(height: 28),
          ],
      ],
    );
  }
}

class _Need extends StatelessWidget {
  const _Need({super.key, required this.need});

  final OwnNeed need;

  @override
  Widget build(BuildContext context) {
    final OwnNeed(:id, :what, :gift, :state) = need;
    final open = state == NeedState.waiting || state == NeedState.assigned;
    return SharingBlock(
      title: what,
      standing: describeNeed(need),
      facts: [
        if (gift != null && gift != what) 'Para ti: $gift',
        if (state == NeedState.assigned && need.prescription)
          'Lleva tu fórmula médica vigente. No guardamos copia.',
      ],
      actions: [
        if (state == NeedState.handed)
          ActionButton(
            label: 'Ya lo recibí',
            style: goStyle(),
            onPressed: () =>
                changeSharing(context, (sharing) => sharing.received(id)),
          )
        else
          ConfirmButton(
            removes: true,
            label: open ? 'Ya no lo necesito' : 'Quitar de la lista',
            message: 'Borramos lo que pediste.',
            confirmLabel: 'Sí, borrarlo',
            onConfirm: () =>
                changeSharing(context, (sharing) => sharing.withdrawNeed(id)),
          ),
      ],
    );
  }
}

class _Gift extends StatelessWidget {
  const _Gift({super.key, required this.gift});

  final OwnGift gift;

  @override
  Widget build(BuildContext context) => SharingBlock(
    title: gift.title,
    standing: describeGift(gift),
    facts: [
      if (gift.expiresOn case final day?)
        'Medicina. Vence el ${formatDate(day)}',
    ],
    actions: [
      if (gift.state != GiftState.handed)
        ConfirmButton(
          removes: true,
          label: 'Retirar',
          message: gift.atChurch
              ? 'Deja de estar disponible. Pasa por la iglesia a recogerlo.'
              : 'Deja de estar disponible y lo borramos.',
          confirmLabel: 'Sí, retirarlo',
          onConfirm: () => changeSharing(
            context,
            (sharing) => sharing.withdrawGift(gift.id),
          ),
        ),
    ],
  );
}

class _Thing extends StatefulWidget {
  const _Thing({super.key, required this.thing});

  final OwnThing thing;

  @override
  State<_Thing> createState() => _ThingState();
}

class _ThingState extends State<_Thing> {
  bool _changing = false;

  @override
  Widget build(BuildContext context) {
    final thing = widget.thing;
    return SharingBlock(
      title: thing.title,
      standing: describeThing(thing),
      actions: _changing
          ? [
              ThingForm(
                thing: thing,
                onClose: () {
                  if (mounted) setState(() => _changing = false);
                },
              ),
            ]
          : [
              OutlinedButton(
                onPressed: () => setState(() => _changing = true),
                child: const Text('Cambiar'),
              ),
              ConfirmButton(
                removes: true,
                label: 'Dejar de prestarlo',
                message:
                    'Nadie más podrá pedirlo y cancelamos lo que no se ha '
                    'entregado. Si alguien lo tiene, ese préstamo sigue hasta '
                    'que lo devuelva.',
                confirmLabel: 'Sí, dejar de prestarlo',
                onConfirm: () => changeSharing(
                  context,
                  (sharing) => sharing.withdrawThing(thing.id),
                ),
              ),
            ],
    );
  }
}
