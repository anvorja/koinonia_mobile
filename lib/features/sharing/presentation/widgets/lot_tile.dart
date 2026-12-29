import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'sharing_block.dart';

enum _Open { count, discard, movements }

/// Something that is in the church.
class LotTile extends StatefulWidget {
  const LotTile({super.key, required this.lot, required this.health});

  final Lot lot;

  /// The reader may check medicines.
  final bool health;

  @override
  State<LotTile> createState() => _LotTileState();
}

class _LotTileState extends State<LotTile> {
  _Open? _open;
  late bool _prescription = widget.lot.prescription;

  void _close() {
    if (mounted) setState(() => _open = null);
  }

  Widget _button(_Open part, String label) => OutlinedButton(
    onPressed: () => setState(() => _open = part),
    child: Text(label),
  );

  @override
  Widget build(BuildContext context) {
    final lot = widget.lot;
    final correcting = _open == _Open.count || _open == _Open.discard;
    return SharingBlock(
      title: lot.supply.title,
      standing: lot.supply.amount,
      facts: [
        switch (lot.expiresOn) {
          null => null,
          final day when lot.expired =>
            'Venció el ${formatDate(day)}. No se puede entregar.',
          final day when lot.soon => 'Vence pronto, el ${formatDate(day)}.',
          final day => 'Vence el ${formatDate(day)}.',
        },
        if (lot.prescription) 'Exige fórmula médica.',
        if (lot.needsCheck) 'Falta que la revise el área de la salud.',
      ],
      actions: [
        if (correcting)
          _CorrectForm(
            lot: lot,
            counting: _open == _Open.count,
            onClose: _close,
          )
        else ...[
          if (lot.needsCheck && widget.health && !lot.expired) ..._check(lot),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _button(_Open.count, 'Corregir cantidad'),
              _button(_Open.discard, 'Descartar'),
              if (_open == _Open.movements)
                TextButton(
                  onPressed: _close,
                  child: const Text('Ocultar movimientos'),
                )
              else
                TextButton(
                  onPressed: () => setState(() => _open = _Open.movements),
                  child: const Text('Ver movimientos'),
                ),
            ],
          ),
          if (_open == _Open.movements) _Movements(lotId: lot.id),
        ],
      ],
    );
  }

  List<Widget> _check(Lot lot) => [
    CheckField(
      label: 'Exige fórmula médica',
      value: _prescription,
      // Nobody makes it easier to get than who received it said.
      onChanged: (checked) =>
          setState(() => _prescription = checked || lot.prescription),
    ),
    ActionButton(
      label: 'Está bien',
      style: goStyle(),
      onPressed: () => changeStore(
        context,
        (store) => store.approve(lot.id, prescription: _prescription),
      ),
    ),
    TextAction(
      label: 'No se puede entregar',
      field: 'Por qué no se puede entregar',
      help: 'Sale del inventario y el motivo queda guardado.',
      maxLength: 500,
      send: 'Guardar',
      onSend: (reason) =>
          changeStore(context, (store) => store.reject(lot.id, reason)),
    ),
  ];
}

class _CorrectForm extends StatefulWidget {
  const _CorrectForm({
    required this.lot,
    required this.counting,
    required this.onClose,
  });

  final Lot lot;
  final bool counting;
  final VoidCallback onClose;

  @override
  State<_CorrectForm> createState() => _CorrectFormState();
}

class _CorrectFormState extends State<_CorrectForm> with Attempt {
  final _quantity = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _quantity.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final quantity = int.tryParse(_quantity.text.trim());
    final reason = _reason.text.trim();
    if (quantity == null || reason.isEmpty) {
      return setState(() => error = 'Escribe la cantidad y el motivo.');
    }
    final lot = widget.lot;
    final done = await attempt(
      () => changeStore(
        context,
        (store) => widget.counting
            ? store.count(lot, quantity, reason)
            : store.discard(lot, quantity, reason),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: widget.counting ? 'Cuánto hay de verdad' : 'Cuánto se descarta',
        controller: _quantity,
        maxLength: 6,
        keyboardType: TextInputType.number,
        help: 'Hay anotado: ${widget.lot.supply.amount}.',
      ),
      LabeledField(
        label: 'Motivo',
        controller: _reason,
        maxLength: 500,
        maxLines: 4,
        help:
            'Queda guardado con tu nombre. No escribas nombres de otras '
            'personas.',
      ),
      if (error case final error?) FormError(error),
      FormButtons(
        label: widget.counting ? 'Guardar la cantidad' : 'Sí, descartar',
        busy: busy,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}

class _Movements extends ConsumerWidget {
  const _Movements({required this.lotId});

  final String lotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncSection<Movement>(
    value: ref.watch(movementsProvider(lotId)),
    empty: 'Sin movimientos.',
    onRetry: () => ref.invalidate(movementsProvider(lotId)),
    builder: (movements) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        for (final Movement(:change, :kind, :reason, :who, when: day)
            in movements)
          Text(
            '${change > 0 ? '+$change' : change} ${_labelOf(kind)}'
            '${reason == null ? '' : ': $reason'}\n'
            '${formatDate(day)}, $who',
          ),
      ],
    ),
  );

  static String _labelOf(String kind) => switch (kind) {
    'RECEIVED' => 'Llegó',
    'DELIVERED' => 'Salió en una entrega',
    'PUT_BACK' => 'Volvió, porque no se entregó',
    'COUNTED' => 'Se corrigió la cantidad',
    'DISCARDED' => 'Se descartó',
    _ => 'Cambió',
  };
}
