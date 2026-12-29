import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';

/// Fills a delivery with what some families receive. Hidden when there is not
/// enough for any.
class KitPicker extends ConsumerStatefulWidget {
  const KitPicker({super.key, required this.onPick, this.single = false});

  final ValueChanged<List<Wish>> onPick;

  /// It is for one person.
  final bool single;

  @override
  ConsumerState<KitPicker> createState() => _KitPickerState();
}

class _KitPickerState extends ConsumerState<KitPicker> with Attempt {
  final _families = TextEditingController(text: '1');
  String? _chosen;
  bool _done = false;

  @override
  void dispose() {
    _families.dispose();
    super.dispose();
  }

  Future<void> _fill(Kit kit) async {
    FocusScope.of(context).unfocus();
    setState(() => _done = false);
    final families = widget.single
        ? 1
        : int.tryParse(_families.text.trim()) ?? 0;
    if (families < 1) {
      return setState(() => error = 'Escribe para cuántas familias.');
    }
    final done = await attempt(
      () async => widget.onPick(
        await ref.read(storeRepositoryProvider).pickKit(kit.id, families),
      ),
    );
    if (done && mounted) setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final ready = {
      for (final kit in ref.watch(kitsProvider).value ?? const <Kit>[])
        if (kit.complete > 0) kit.id: kit,
    };
    if (ready.isEmpty) return const SizedBox.shrink();
    final kit = ready[_chosen];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceField<String?>(
          label: 'Llenar con un mercado (opcional)',
          hint: 'Ninguno',
          value: kit?.id,
          options: {
            null: 'Ninguno',
            for (final each in ready.values)
              each.id: '${each.name}: alcanza para ${each.complete}',
          },
          onChanged: (id) => setState(() {
            _chosen = id;
            _done = false;
            error = null;
          }),
        ),
        if (kit != null) ...[
          if (!widget.single)
            LabeledField(
              label: 'Para cuántas familias',
              controller: _families,
              maxLength: 4,
              keyboardType: TextInputType.number,
            ),
          const Text(
            'Toma primero lo que vence antes. Después puedes cambiar las '
            'cantidades.',
          ),
          const SizedBox(height: 12),
          if (error case final error?) FormError(error),
          if (_done) const Text('Listo. Revisa las cantidades.'),
          OutlinedButton(
            onPressed: busy ? null : () => _fill(kit),
            child: Text(busy ? 'Buscando…' : 'Llenar cantidades'),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}
