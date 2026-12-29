import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/store.dart';
import '../providers/store_providers.dart';
import '../widgets/arrival_form.dart';
import '../widgets/deliveries.dart';
import '../widgets/handovers.dart';
import '../widgets/kits.dart';
import '../widgets/lot_tile.dart';
import '../widgets/sharing_block.dart';
import '../widgets/wanted_desk.dart';

/// For the office and for who a pastor let work in the inventory. The server
/// decides, and each one sees what is theirs.
class StorePage extends StatelessWidget {
  const StorePage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.store.label,
    allowed: (account) => account.communityAccess,
    builder: (_) => const _StoreDesk(),
  );
}

class _StoreDesk extends ConsumerWidget {
  const _StoreDesk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(storeAccessProvider);
    return SubPage(
      title: OfficeWork.store.label,
      description: 'Lo que llega, lo que hay y lo que sale.',
      onRefresh: () async => ref
        ..invalidate(storeAccessProvider)
        ..invalidate(storeProvider)
        ..invalidate(kitsProvider)
        ..invalidate(handoversProvider)
        ..invalidate(deliveriesProvider)
        ..invalidate(wantedProvider),
      children: switch (reading.value) {
        StoreAccess(works: false) => const [
          Text(
            'El inventario es para la oficina y para quienes un pastor '
            'autorizó.',
          ),
        ],
        final access? => _parts(ref, access),
        null when reading.hasError && !reading.isLoading => [
          ErrorNotice(
            error: reading.error!,
            onRetry: () => ref.invalidate(storeAccessProvider),
          ),
        ],
        null => const [LoadingNotice()],
      },
    );
  }

  List<Widget> _parts(WidgetRef ref, StoreAccess access) {
    final reading = ref.watch(storeProvider);
    final store = reading.value;
    if (store == null) {
      return [
        if (reading.hasError && !reading.isLoading)
          ErrorNotice(
            error: reading.error!,
            onRetry: () => ref.invalidate(storeProvider),
          )
        else
          const LoadingNotice(),
      ];
    }
    return [
      if (access.officer || access.keeper) ...[
        const SectionTitle('Por llegar'),
        if (store.offers.isEmpty)
          const Text('Nadie ha dicho que trae algo.')
        else
          Panel(
            children: [
              for (final each in store.offers)
                _Offer(
                  key: ValueKey(each.id),
                  offer: each,
                  allowed: access.categories,
                ),
            ],
          ),
        const SizedBox(height: 28),
      ],
      const Handovers(),
      _Shelves(lots: store.lots, access: access),
      if (access.officer || access.keeper)
        Kits(lots: store.lots, officer: access.officer),
      Deliveries(lots: store.lots, health: access.health),
      if (access.officer) WantedDesk(store: store),
    ];
  }
}

class _Offer extends StatefulWidget {
  const _Offer({super.key, required this.offer, required this.allowed});

  final ExpectedOffer offer;
  final List<Category> allowed;

  @override
  State<_Offer> createState() => _OfferState();
}

class _OfferState extends State<_Offer> {
  bool _receiving = false;

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    return SharingBlock(
      title: offer.supply.described,
      facts: [
        'Lo trae ${offer.giver}. Avisó el ${formatDate(offer.createdAt)}.',
        if (offer.mine) 'Es tuyo. Lo recibe otra persona.',
      ],
      actions: [
        if (_receiving)
          ArrivalForm(
            offer: offer,
            allowed: widget.allowed,
            onClose: () {
              if (mounted) setState(() => _receiving = false);
            },
          )
        else if (!offer.mine) ...[
          FilledButton(
            style: goStyle(),
            onPressed: () => setState(() => _receiving = true),
            child: const Text('Ya llegó'),
          ),
          TextAction(
            label: 'No recibir',
            field: 'Por qué no se puede recibir',
            help: 'Lo lee quien lo trae.',
            maxLength: 500,
            send: 'Enviar',
            onSend: (reason) =>
                changeStore(context, (store) => store.refuse(offer.id, reason)),
          ),
        ],
      ],
    );
  }
}

class _Shelves extends StatefulWidget {
  const _Shelves({required this.lots, required this.access});

  final List<Lot> lots;
  final StoreAccess access;

  @override
  State<_Shelves> createState() => _ShelvesState();
}

class _ShelvesState extends State<_Shelves> {
  bool _writing = false;
  Category? _only;

  @override
  Widget build(BuildContext context) {
    final present = [
      for (final each in widget.access.categories)
        if (widget.lots.any((lot) => lot.supply.category == each)) each,
    ];
    // The last one of a category may have left.
    final only = present.contains(_only) ? _only : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('En la iglesia'),
        if (_writing)
          ArrivalForm(
            allowed: widget.access.categories,
            onClose: () {
              if (mounted) setState(() => _writing = false);
            },
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton(
              style: goStyle(),
              onPressed: () => setState(() => _writing = true),
              child: const Text('Anotar lo que llegó'),
            ),
          ),
        const SizedBox(height: 16),
        if (present.isEmpty) const Text('El inventario está vacío.'),
        if (present.length > 1)
          ChoiceField<Category?>(
            label: 'Ver solo',
            hint: 'Todas las categorías',
            value: only,
            options: {
              null: 'Todas las categorías',
              for (final each in present) each: each.label,
            },
            onChanged: (category) => setState(() => _only = category),
          ),
        for (final category in present)
          if (only == null || category == only) ...[
            Text(
              category.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Panel(
              children: [
                for (final lot in widget.lots)
                  if (lot.supply.category == category)
                    LotTile(
                      key: ValueKey((lot.id, lot.version)),
                      lot: lot,
                      health: widget.access.health,
                    ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        const SizedBox(height: 12),
      ],
    );
  }
}
