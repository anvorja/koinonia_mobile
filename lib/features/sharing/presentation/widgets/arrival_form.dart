import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'sharing_block.dart';
import 'supply_fields.dart';

/// Someone counts what is in front of them.
class ArrivalForm extends StatefulWidget {
  const ArrivalForm({
    super.key,
    required this.allowed,
    required this.onClose,
    this.offer,
  });

  final List<Category> allowed;
  final VoidCallback onClose;

  /// What the person said; without it, they came without saying it.
  final ExpectedOffer? offer;

  @override
  State<ArrivalForm> createState() => _ArrivalFormState();
}

class _ArrivalFormState extends State<ArrivalForm> with Attempt {
  late final _draft = SupplyDraft(widget.offer?.supply);
  DateTime? _expiresOn;
  bool _prescription = false;
  bool _fit = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final supply = _draft.supply;
    if (supply == null) return setState(() => error = incompleteSupply);
    if (supply.category.dated && _expiresOn == null) {
      return setState(() => error = 'Escribe la fecha de vencimiento.');
    }
    final done = await attempt(
      () => changeStore(
        context,
        (store) => store.receive((
          supply: supply,
          expiresOn: _expiresOn,
          prescription: _prescription,
          fit: _fit,
        ), offerId: widget.offer?.id),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final dated = _draft.category?.dated ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SupplyFields(
          draft: _draft,
          allowed: widget.allowed,
          onChanged: () => setState(() => error = null),
        ),
        DateField(
          key: ValueKey(dated),
          label: dated ? 'Fecha de vencimiento' : 'Vence el (opcional)',
          value: _expiresOn,
          daysAhead: 3650,
          optional: !dated,
          help:
              'La que dice el empaque. Si hay varias fechas, anota cada una '
              'por aparte.',
          onChanged: (day) => setState(() => _expiresOn = day),
        ),
        if (_draft.category == Category.medicines) ...[
          CheckField(
            label: 'Exige fórmula médica',
            help: 'Los antibióticos siempre la exigen.',
            value: _prescription,
            onChanged: (checked) => setState(() => _prescription = checked),
          ),
          CheckField(
            label: fitLabel,
            value: _fit,
            onChanged: (checked) => setState(() => _fit = checked),
          ),
        ],
        const SizedBox(height: 8),
        if (error case final error?) FormError(error),
        FormButtons(
          label: 'Sumar al inventario',
          busy: busy,
          onSend: _send,
          onClose: widget.onClose,
        ),
      ],
    );
  }
}
