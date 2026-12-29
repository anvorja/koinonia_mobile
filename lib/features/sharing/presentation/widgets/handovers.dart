import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'sharing_block.dart';

/// What is set apart for people who asked for help.
class Handovers extends ConsumerWidget {
  const Handovers({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionTitle('Entregas a personas'),
      const Text(
        'No le cuentes a nadie quién recoge ni qué recibe. Queda registro cada '
        'vez que abres esta lista.',
      ),
      const SizedBox(height: 16),
      AsyncSection<Handover>(
        value: ref.watch(handoversProvider),
        empty: 'No hay nada separado para recoger.',
        onRetry: () => ref.invalidate(handoversProvider),
        builder: (handovers) => Panel(
          children: [
            for (final each in handovers)
              _Handover(
                key: ValueKey((each.needId, each.version)),
                handover: each,
              ),
          ],
        ),
      ),
      const SizedBox(height: 28),
    ],
  );
}

class _Handover extends StatefulWidget {
  const _Handover({super.key, required this.handover});

  final Handover handover;

  @override
  State<_Handover> createState() => _HandoverState();
}

class _HandoverState extends State<_Handover> with Attempt {
  bool _open = false;
  bool _seen = false;

  Future<void> _send() async {
    final done = await attempt(
      () => changeStore(
        context,
        (store) => store.hand(widget.handover, prescriptionSeen: _seen),
      ),
    );
    if (done && mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    final Handover(:person, :lines, :mine, :able, :prescription) =
        widget.handover;
    return SharingBlock(
      title: person,
      facts: [
        for (final line in lines) line.supply.described,
        if (mine)
          'Es para ti. Te lo entrega otra persona.'
        else if (!able)
          'Lo entrega la persona del área de la salud.',
      ],
      actions: [
        if (able && !mine)
          if (_open) ...[
            Text('Confirma que $person ya lo recibió.'),
            if (prescription)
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
              onSend: prescription && !_seen ? null : _send,
              onClose: () => setState(() => _open = false),
            ),
          ] else
            FilledButton(
              style: goStyle(),
              onPressed: () => setState(() => _open = true),
              child: const Text('Ya se entregó'),
            ),
      ],
    );
  }
}
