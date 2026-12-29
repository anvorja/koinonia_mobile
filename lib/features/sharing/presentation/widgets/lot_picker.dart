import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/store.dart';

/// How much of each lot is being taken.
class Picked {
  final _fields = <String, TextEditingController>{};

  TextEditingController of(Lot lot) =>
      _fields.putIfAbsent(lot.id, TextEditingController.new);

  /// Of those that are still offered.
  List<Wish> among(Iterable<Lot> lots) => [
    for (final lot in lots)
      if (int.tryParse(_fields[lot.id]?.text.trim() ?? '') case final quantity?
          when quantity > 0)
        (lotId: lot.id, quantity: quantity),
  ];

  /// Replaces everything that was written.
  void fill(List<Wish> wishes) {
    for (final field in _fields.values) {
      field.clear();
    }
    for (final (:lotId, :quantity) in wishes) {
      _fields.putIfAbsent(lotId, TextEditingController.new).text = '$quantity';
    }
  }

  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
  }
}

const nothingPicked = 'Escribe cuánto sale de al menos una cosa.';

/// What may leave the church today. What expires first goes first.
class LotPicker extends StatelessWidget {
  const LotPicker({super.key, required this.lots, required this.picked});

  final Iterable<Lot> lots;
  final Picked picked;

  @override
  Widget build(BuildContext context) {
    if (lots.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Text('Por ahora no hay nada que se pueda entregar.'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Qué y cuánto sale',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        for (final lot in lots)
          LabeledField(
            key: ValueKey(lot.id),
            label: lot.supply.title,
            controller: picked.of(lot),
            maxLength: 6,
            keyboardType: TextInputType.number,
            help: [
              'Hay ${lot.supply.amount}',
              if (lot.expiresOn case final day?) 'Vence el ${formatDate(day)}',
              if (lot.prescription) 'Exige fórmula médica',
            ].join('. '),
          ),
      ],
    );
  }
}
