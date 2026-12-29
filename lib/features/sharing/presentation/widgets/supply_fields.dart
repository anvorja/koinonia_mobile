import 'package:flutter/material.dart';

import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/store.dart';

/// What is being written about something that arrives.
class SupplyDraft {
  SupplyDraft([Supply? supply])
    : category = supply?.category,
      measure = supply?.measure ?? Measure.unit,
      name = TextEditingController(text: supply?.name),
      size = TextEditingController(text: supply?.size),
      quantity = TextEditingController(text: supply?.quantity.toString());

  Category? category;
  Measure measure;
  final TextEditingController name;
  final TextEditingController size;
  final TextEditingController quantity;

  void dispose() {
    name.dispose();
    size.dispose();
    quantity.dispose();
  }

  /// Null while something is missing. A size that no longer applies is left
  /// out.
  Supply? get supply {
    final chosen = category;
    final count = int.tryParse(quantity.text.trim()) ?? 0;
    final what = name.text.trim();
    if (chosen == null || what.isEmpty || count <= 0) return null;
    return Supply(
      category: chosen,
      name: what,
      size: chosen.sized ? size.text.trim() : null,
      measure: measure,
      quantity: count,
    );
  }
}

class SupplyFields extends StatelessWidget {
  const SupplyFields({
    super.key,
    required this.draft,
    required this.onChanged,
    this.allowed = Category.values,
    this.quantityLabel = 'Cantidad',
  });

  final SupplyDraft draft;
  final VoidCallback onChanged;
  final List<Category> allowed;
  final String quantityLabel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ChoiceField<Category>(
        label: 'Categoría',
        hint: 'Elige una',
        value: draft.category,
        options: {for (final each in allowed) each: each.label},
        onChanged: (category) {
          draft.category = category;
          onChanged();
        },
      ),
      LabeledField(
        label: 'Qué es',
        controller: draft.name,
        maxLength: 80,
        help: 'Una sola cosa. Por ejemplo, atún en agua.',
      ),
      if (draft.category?.sized ?? false)
        LabeledField(
          label: 'Talla (opcional)',
          controller: draft.size,
          maxLength: 20,
        ),
      LabeledField(
        label: quantityLabel,
        controller: draft.quantity,
        maxLength: 6,
        keyboardType: TextInputType.number,
      ),
      ChoiceField<Measure>(
        label: 'Se cuenta por',
        value: draft.measure,
        options: {for (final each in Measure.values) each: each.many},
        onChanged: (measure) {
          draft.measure = measure ?? draft.measure;
          onChanged();
        },
      ),
    ],
  );
}

/// Only true medicines ask for it.
const fitLabel =
    'Está cerrada y en su empaque, no es de control especial y no necesita '
    'nevera';

const incompleteSupply = 'Escribe la categoría, qué es y la cantidad.';
