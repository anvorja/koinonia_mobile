import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import 'sharing_block.dart';
import 'supply_fields.dart';

/// Only for who a pastor let work in the inventory, and for the office.
class StoreNotice extends ConsumerWidget {
  const StoreNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(storeAccessProvider).value;
    if (access == null || !access.works) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Inventario de donaciones'),
          Text(
            access.waiting > 0
                ? 'Hay ${access.waiting} por atender.'
                : 'Por ahora no hay nada por atender.',
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.go('/inicio/donaciones/inventario'),
            child: const Text('Abrir el inventario'),
          ),
        ],
      ),
    );
  }
}

/// What people bring in quantity, for the inventory of the church.
class Supplies extends ConsumerStatefulWidget {
  const Supplies({super.key, required this.ready});

  final bool ready;

  @override
  ConsumerState<Supplies> createState() => _SuppliesState();
}

class _SuppliesState extends ConsumerState<Supplies> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final offers = ref.watch(ownOffersProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Insumos para la iglesia'),
        const Text(
          'Ropa, alimentos no perecederos, agua, aseo, colchonetas, medicinas '
          'y más. La iglesia los guarda y los reparte.',
        ),
        const SizedBox(height: 16),
        if (_writing)
          _BringForm(
            onClose: () {
              if (mounted) setState(() => _writing = false);
            },
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              if (widget.ready)
                FilledButton(
                  style: goStyle(),
                  onPressed: () => setState(() => _writing = true),
                  child: const Text('Traer insumos'),
                ),
              OutlinedButton(
                onPressed: () => context.go('/inicio/se-necesita'),
                child: const Text('Qué se necesita hoy'),
              ),
            ],
          ),
        if (offers.isNotEmpty) ...[
          const SizedBox(height: 16),
          Panel(
            children: [
              for (final each in offers)
                SharingBlock(
                  key: ValueKey(each.id),
                  title: each.supply.described,
                  standing: switch (each) {
                    OwnOffer(expected: true) =>
                      'Llévalo a la iglesia cuando puedas',
                    OwnOffer(received: true) =>
                      'Ya llegó a la iglesia. ¡Gracias!',
                    _ => 'No se pudo recibir: ${each.reason}',
                  },
                  actions: [
                    if (each.expected)
                      ConfirmButton(
                        label: 'Ya no lo traigo',
                        message:
                            'Quitamos «${each.supply.name}» de la lista de lo '
                            'que esperamos.',
                        confirmLabel: 'Sí, quitarlo',
                        onConfirm: () => changeStore(
                          context,
                          (store) => store.withdraw(each.id),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ],
        const SizedBox(height: 28),
      ],
    );
  }
}

class _BringForm extends StatefulWidget {
  const _BringForm({required this.onClose});

  final VoidCallback onClose;

  @override
  State<_BringForm> createState() => _BringFormState();
}

class _BringFormState extends State<_BringForm> with Attempt {
  final _draft = SupplyDraft();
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
    final done = await attempt(
      () => changeStore(context, (store) => store.bring(supply, fit: _fit)),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SupplyFields(
        draft: _draft,
        onChanged: () => setState(() => error = null),
      ),
      if (_draft.category case final category?) _Suggestion(category),
      if (_draft.category == Category.medicines)
        CheckField(
          label: fitLabel,
          value: _fit,
          onChanged: (checked) => setState(() => _fit = checked),
        ),
      const Text(
        'No recibimos dinero, alcohol, comida abierta ni nada vencido.',
      ),
      const SizedBox(height: 16),
      if (error case final error?) FormError(error),
      FormButtons(
        label: 'Voy a traerlo',
        busy: busy,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}

/// Only when there is already plenty of that. The person decides.
class _Suggestion extends ConsumerWidget {
  const _Suggestion(this.category);

  final Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wanted = ref.watch(wantedProvider).value ?? const [];
    final chosen = wanted
        .where((each) => each.category == category)
        .firstOrNull;
    if (chosen?.level != Level.enough) return const SizedBox.shrink();
    final better = wanted.where((each) => each.level != Level.enough);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Semantics(
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              'Por ahora hay suficiente de esto.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (chosen?.note case final note?) Text(note),
            if (better.isNotEmpty) ...[
              const Text('Hoy hace más falta:'),
              for (final each in better)
                Text(
                  '${each.category.label} (${each.level.label.toLowerCase()})',
                ),
            ],
            const Text('Si igual quieres traerlo, puedes.'),
          ],
        ),
      ),
    );
  }
}
