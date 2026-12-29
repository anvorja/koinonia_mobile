import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'sharing_block.dart';
import 'supply_fields.dart';

/// What each family receives. It is counted as in the inventory, so it can be
/// copied from there.
class KitForm extends StatefulWidget {
  const KitForm({
    super.key,
    this.kit,
    required this.lots,
    required this.onClose,
  });

  final Kit? kit;
  final List<Lot> lots;
  final VoidCallback onClose;

  @override
  State<KitForm> createState() => _KitFormState();
}

class _KitFormState extends State<KitForm> with Attempt {
  // The health team hands medicines over to each person.
  static final _allowed = [
    for (final each in Category.values)
      if (each != Category.medicines) each,
  ];

  late final _name = TextEditingController(text: widget.kit?.name);
  late final _families = TextEditingController(
    text: widget.kit?.families.toString(),
  );
  late final _supplies = [
    for (final each in widget.kit?.lines ?? const <KitLine>[]) each.supply,
  ];
  var _draft = SupplyDraft();

  @override
  void dispose() {
    _name.dispose();
    _families.dispose();
    _draft.dispose();
    super.dispose();
  }

  void _write(SupplyDraft next) {
    final before = _draft;
    setState(() {
      _draft = next;
      error = null;
    });
    // Its fields are still on the screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
  }

  void _add() {
    final supply = _draft.supply;
    if (supply == null) return setState(() => error = incompleteSupply);
    _supplies.add(supply);
    _write(SupplyDraft());
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    final families = int.tryParse(_families.text.trim()) ?? 0;
    if (name.isEmpty || families < 1) {
      return setState(
        () => error = 'Escribe el nombre y para cuántas familias.',
      );
    }
    // What was written but not added yet is not lost.
    final supplies = [..._supplies, ?_draft.supply];
    if (supplies.isEmpty) {
      return setState(() => error = 'Agrega lo que recibe cada familia.');
    }
    final done = await attempt(
      () => changeStore(
        context,
        (store) => store.saveKit(
          widget.kit,
          name: name,
          families: families,
          supplies: supplies,
        ),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme.titleMedium;
    final known = <String, Supply>{
      for (final Lot(:supply) in widget.lots)
        if (supply.category != Category.medicines)
          '${supply.title}, por ${supply.measure.many}': supply,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Nombre',
          controller: _name,
          maxLength: 80,
          help: 'Por ejemplo, mercado básico.',
        ),
        LabeledField(
          label: 'Para cuántas familias lo quieres',
          controller: _families,
          maxLength: 4,
          keyboardType: TextInputType.number,
        ),
        Text('Qué recibe cada familia', style: titles),
        const SizedBox(height: 8),
        if (_supplies.isEmpty) const Text('Todavía no has agregado nada.'),
        for (final each in _supplies)
          Row(
            children: [
              Expanded(child: Text(each.described)),
              TextButton(
                onPressed: () => setState(() => _supplies.remove(each)),
                child: Text('Sacar', semanticsLabel: 'Sacar ${each.title}'),
              ),
            ],
          ),
        const SizedBox(height: 20),
        Text('Agregar algo', style: titles),
        const SizedBox(height: 12),
        if (known.isNotEmpty)
          ChoiceField<String>(
            key: ValueKey(('copy', _draft)),
            label: 'Copiar del inventario (opcional)',
            hint: 'Elige una cosa',
            value: null,
            options: {for (final each in known.keys) each: each},
            onChanged: (chosen) {
              final supply = known[chosen];
              if (supply == null) return;
              final next = SupplyDraft(supply);
              next.quantity.clear();
              _write(next);
            },
          ),
        SupplyFields(
          key: ObjectKey(_draft),
          draft: _draft,
          allowed: _allowed,
          quantityLabel: 'Cantidad por familia',
          onChanged: () => setState(() {}),
        ),
        OutlinedButton(onPressed: _add, child: const Text('Agregar')),
        const SizedBox(height: 20),
        if (error case final error?) FormError(error),
        FormButtons(
          label: 'Guardar mercado',
          busy: busy,
          onSend: _send,
          onClose: widget.onClose,
        ),
      ],
    );
  }
}
