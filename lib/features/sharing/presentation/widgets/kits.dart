import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'kit_form.dart';
import 'sharing_block.dart';

/// For how many families there is enough. The office writes what each one
/// receives.
class Kits extends ConsumerStatefulWidget {
  const Kits({super.key, required this.lots, required this.officer});

  final List<Lot> lots;
  final bool officer;

  @override
  ConsumerState<Kits> createState() => _KitsState();
}

class _KitsState extends ConsumerState<Kits> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionTitle('Mercados por familia'),
      const Text(
        'Para cuántas familias alcanza lo que hay y qué falta para las demás.',
      ),
      const SizedBox(height: 16),
      if (_writing)
        KitForm(
          lots: widget.lots,
          onClose: () {
            if (mounted) setState(() => _writing = false);
          },
        )
      else if (widget.officer)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            style: goStyle(),
            onPressed: () => setState(() => _writing = true),
            child: const Text('Nuevo mercado'),
          ),
        ),
      const SizedBox(height: 16),
      AsyncSection<Kit>(
        value: ref.watch(kitsProvider),
        empty: widget.officer
            ? 'Escribe qué recibe cada familia y te decimos para cuántas '
                  'alcanza.'
            : 'La oficina todavía no ha escrito qué recibe cada familia.',
        onRetry: () => ref.invalidate(kitsProvider),
        builder: (kits) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              children: [
                for (final kit in kits)
                  _KitTile(
                    key: ValueKey((kit.id, kit.version)),
                    kit: kit,
                    lots: widget.lots,
                    officer: widget.officer,
                  ),
              ],
            ),
            if (kits.length > 1) ...[
              const SizedBox(height: 12),
              const Text(
                'Cada mercado se calcula por separado. Si dos llevan lo mismo, '
                'no sumes sus familias.',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 28),
    ],
  );
}

class _KitTile extends StatefulWidget {
  const _KitTile({
    super.key,
    required this.kit,
    required this.lots,
    required this.officer,
  });

  final Kit kit;
  final List<Lot> lots;
  final bool officer;

  @override
  State<_KitTile> createState() => _KitTileState();
}

class _KitTileState extends State<_KitTile> {
  bool _changing = false;

  @override
  Widget build(BuildContext context) {
    final Kit(:id, :name, :families, :complete, :lines) = widget.kit;
    final missing = [
      for (final each in lines)
        if (each.missing > 0) each.supply.name,
    ].join(', ');
    return SharingBlock(
      title: name,
      standing:
          'Alcanza para $complete de $families '
          '${families == 1 ? 'familia' : 'familias'}',
      facts: [
        for (final each in lines)
          '${each.supply.described} por familia. ${each.stock}',
        if (complete > 0)
          'Para entregarlos, usa «Nueva entrega» y elige este mercado.',
      ],
      actions: [
        if (_changing)
          KitForm(
            kit: widget.kit,
            lots: widget.lots,
            onClose: () {
              if (mounted) setState(() => _changing = false);
            },
          )
        else if (widget.officer) ...[
          if (missing.isNotEmpty)
            ConfirmButton(
              label: 'Pedir lo que falta',
              message:
                  'Cualquier persona leerá en «Qué se necesita hoy» que hace '
                  'falta: $missing. No se muestran cantidades. Si esas '
                  'categorías ya tienen una nota, se reemplaza.',
              confirmLabel: 'Pedirlo',
              onConfirm: () =>
                  changeStore(context, (store) => store.askForKit(id)),
            ),
          OutlinedButton(
            onPressed: () => setState(() => _changing = true),
            child: const Text('Cambiar mercado'),
          ),
          ConfirmButton(
            label: 'Quitar',
            message: 'Se borra «$name». Lo que hay en el inventario no cambia.',
            confirmLabel: 'Quitar mercado',
            removes: true,
            onConfirm: () =>
                changeStore(context, (store) => store.deleteKit(id)),
          ),
        ],
      ],
    );
  }
}
