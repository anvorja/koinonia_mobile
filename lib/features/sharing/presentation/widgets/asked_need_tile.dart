import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/sharing.dart';
import '../providers/sharing_providers.dart';
import 'prepare_form.dart';
import 'sharing_block.dart';

enum _Form { gift, store, hand }

/// Someone who asked the church for something.
class AskedNeedTile extends StatefulWidget {
  const AskedNeedTile({super.key, required this.need, required this.gifts});

  final AskedNeed need;

  /// The published ones.
  final List<OfferedGift> gifts;

  @override
  State<AskedNeedTile> createState() => _AskedNeedTileState();
}

class _AskedNeedTileState extends State<AskedNeedTile> with Attempt {
  _Form? _open;
  late String? _giftId = _fitting.any((each) => each.id == widget.need.giftId)
      ? widget.need.giftId
      : null;
  bool _seen = false;

  Iterable<OfferedGift> get _fitting => widget.gifts.where(
    (each) =>
        each.state == GiftState.available &&
        (widget.need.medicine || each.expiresOn == null),
  );

  void _close() {
    if (mounted) setState(() => _open = null);
  }

  Future<void> _send(Future<void> Function() action) async {
    if (await attempt(action)) _close();
  }

  String get _standing {
    final need = widget.need;
    final gift = widget.gifts
        .where((each) => each.id == need.giftId)
        .firstOrNull;
    return switch (need.state) {
      NeedState.handed => 'Falta que la persona confirme que lo recibió.',
      NeedState.assigned when need.ready || need.prepared =>
        'Ya le avisamos que puede recogerlo.',
      NeedState.assigned when gift?.atChurch == false =>
        'Falta que llegue a la iglesia.',
      NeedState.assigned =>
        'Falta que lo revise la persona del área de la salud.',
      _ => 'Espera desde el ${formatDate(toChurchTime(need.createdAt))}.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final need = widget.need;
    final AskedNeed(:person, :gift) = need;
    return SharingBlock(
      title: person,
      standing: _standing,
      facts: [
        '${need.what}${need.medicine ? ' (medicina)' : ''}',
        if (need.state != NeedState.waiting && gift != null)
          'Se le entrega: $gift',
        if (need.mine) 'Es tuyo. Lo atiende otra persona de la oficina.',
      ],
      actions: switch (_open) {
        _ when need.mine => const [],
        _Form.gift => _assign(need),
        _Form.store => [PrepareForm(need: need, onClose: _close)],
        _Form.hand => _hand(need),
        null => _actions(need),
      },
    );
  }

  List<Widget> _actions(AskedNeed need) => [
    if (need.state == NeedState.waiting) ...[
      FilledButton(
        onPressed: () => setState(() => _open = _Form.gift),
        child: const Text('Elegir qué se le entrega'),
      ),
      OutlinedButton(
        onPressed: () => setState(() => _open = _Form.store),
        child: const Text('Elegir del inventario'),
      ),
      TextAction(
        label: 'No podemos ayudar',
        field: 'Qué le respondes',
        help: 'Lo lee solo ${need.person}.',
        maxLength: 500,
        send: 'Responder',
        onSend: (reason) =>
            changeSharing(context, (sharing) => sharing.decline(need, reason)),
      ),
    ],
    if (need.prepared && need.state == NeedState.assigned)
      OutlinedButton(
        onPressed: () => context.go('/perfil/administracion/inventario'),
        child: const Text('Entregar en el inventario'),
      ),
    if (need.ready)
      FilledButton(
        style: goStyle(),
        onPressed: () => setState(() => _open = _Form.hand),
        child: const Text('Ya se entregó'),
      ),
    if (need.state == NeedState.assigned)
      ConfirmButton(
        label: 'Liberar',
        message:
            '${need.person} vuelve a la lista de espera y le avisamos. Lo '
            'que era para esta persona queda disponible.',
        confirmLabel: 'Sí, liberar',
        onConfirm: () =>
            changeSharing(context, (sharing) => sharing.release(need)),
      ),
  ];

  List<Widget> _assign(AskedNeed need) {
    final chosen = _giftId;
    return [
      if (_fitting.isEmpty)
        const Text('Por ahora no hay donaciones disponibles para esto.')
      else
        ChoiceField<String>(
          label: 'Donación',
          hint: 'Elige una',
          value: chosen,
          options: {
            for (final each in _fitting)
              each.id: each.atChurch
                  ? each.title
                  : '${each.title} (todavía no llega)',
          },
          onChanged: (id) => setState(() {
            _giftId = id;
            error = null;
          }),
        ),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Entregarle esto',
        busy: busy,
        onSend: chosen == null
            ? null
            : () => _send(
                () => changeSharing(
                  context,
                  (sharing) => sharing.assign(need, chosen),
                ),
              ),
        onClose: _close,
      ),
    ];
  }

  List<Widget> _hand(AskedNeed need) => [
    Text('Confirma que ${need.person} ya recibió «${need.gift}».'),
    if (need.prescription)
      CheckField(
        label: 'Vi la fórmula médica vigente',
        help: 'No le tomes foto ni guardes copia.',
        value: _seen,
        onChanged: (checked) => setState(() => _seen = checked),
      ),
    if (error case final error?) FormError(error),
    FormButtons(
      label: 'Sí, ya se entregó',
      busy: busy,
      onSend: need.prescription && !_seen
          ? null
          : () => _send(
              () => changeSharing(
                context,
                (sharing) => sharing.hand(need, prescriptionSeen: _seen),
              ),
            ),
      onClose: _close,
    ),
  ];
}
