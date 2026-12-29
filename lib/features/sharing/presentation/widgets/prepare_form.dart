import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/sharing.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'kit_picker.dart';
import 'lot_picker.dart';
import 'sharing_block.dart';

/// Sets something of the inventory apart for one person.
class PrepareForm extends ConsumerStatefulWidget {
  const PrepareForm({super.key, required this.need, required this.onClose});

  final AskedNeed need;
  final VoidCallback onClose;

  @override
  ConsumerState<PrepareForm> createState() => _PrepareFormState();
}

class _PrepareFormState extends ConsumerState<PrepareForm> with Attempt {
  final _picked = Picked();

  @override
  void dispose() {
    _picked.dispose();
    super.dispose();
  }

  Future<void> _send(List<Lot> lots) async {
    FocusScope.of(context).unfocus();
    final wishes = _picked.among(lots);
    if (wishes.isEmpty) return setState(() => error = nothingPicked);
    final done = await attempt(
      () => changeStore(context, (store) => store.prepare(widget.need, wishes)),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final reading = ref.watch(storeProvider);
    final store = reading.value;
    if (store == null) {
      return reading.hasError && !reading.isLoading
          ? ErrorNotice(
              error: reading.error!,
              onRetry: () => ref.invalidate(storeProvider),
            )
          : const LoadingNotice();
    }
    final lots = [
      for (final lot in store.lots)
        if (lot.canLeave &&
            (widget.need.medicine || lot.supply.category != Category.medicines))
          lot,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KitPicker(single: true, onPick: _picked.fill),
        LotPicker(lots: lots, picked: _picked),
        const Text(
          'Queda separado para esta persona y le avisamos que puede recogerlo.',
        ),
        const SizedBox(height: 16),
        if (error case final error?) FormError(error),
        FormButtons(
          label: 'Separar para entregar',
          busy: busy,
          onSend: lots.isEmpty ? null : () => _send(lots),
          onClose: widget.onClose,
        ),
      ],
    );
  }
}
