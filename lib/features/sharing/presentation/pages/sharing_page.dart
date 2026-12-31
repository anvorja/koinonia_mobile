import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/watch_notice.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../volunteers/presentation/widgets/need_notice.dart';
import '../../domain/entities/sharing.dart';
import '../providers/sharing_providers.dart';
import '../providers/store_providers.dart';
import '../sharing_labels.dart';
import '../widgets/medicines.dart';
import '../widgets/own_items.dart';
import '../widgets/sharing_block.dart';
import '../widgets/sharing_forms.dart';
import '../widgets/supplies.dart';

enum _Form { give, need, lend }

class SharingPage extends ConsumerStatefulWidget {
  const SharingPage({super.key});

  @override
  ConsumerState<SharingPage> createState() => _SharingPageState();
}

class _SharingPageState extends ConsumerState<SharingPage> {
  _Form? _open;

  void _close() {
    if (mounted) setState(() => _open = null);
  }

  void _refresh() => ref
    ..invalidate(catalogueProvider)
    ..invalidate(ownSharingProvider)
    ..invalidate(medicinesProvider)
    ..invalidate(ownOffersProvider)
    ..invalidate(storeAccessProvider)
    ..invalidate(wantedProvider);

  Widget _button(_Form form, String label, {bool main = true}) => main
      ? FilledButton(
          style: goStyle(),
          onPressed: () => setState(() => _open = form),
          child: Text(label),
        )
      : OutlinedButton(
          onPressed: () => setState(() => _open = form),
          child: Text(label),
        );

  @override
  Widget build(BuildContext context) {
    final watching = ref.watch(watchingProvider);
    final catalogue = ref.watch(catalogueProvider);
    // Who asked for something is only for them and the office.
    final reading = watching
        ? const AsyncValue<OwnSharing?>.data(null)
        : ref.watch(ownSharingProvider);
    final medicines = watching ? null : ref.watch(medicinesProvider).value;
    final own = reading.value;
    final need = own?.need;
    final ready = own != null && need == null;
    final mine = {...?own?.gifts.map((each) => each.id)};
    return SubPage(
      title: 'Donaciones y préstamos',
      description:
          'Da lo que ya no usas, pide lo que te hace falta y presta lo que '
          'otros necesitan por unos días. Solo cosas, nunca dinero.',
      onRefresh: () async => _refresh(),
      children: [
        const WatchNotice(),
        if (reading.hasError && own == null && !reading.isLoading) ...[
          ErrorNotice(
            error: reading.error!,
            onRetry: () => ref.invalidate(ownSharingProvider),
          ),
          const SizedBox(height: 28),
        ],
        if (need != null)
          VolunteerNeedNotice(need, purpose: 'donar, pedir o prestar'),
        if (!watching) const StoreNotice(),
        if (medicines != null) Medicines(waiting: medicines),
        if (own != null) OwnItems(own: own),
        if (watching)
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton(
                onPressed: () => context.go('/inicio/se-necesita'),
                child: const Text('Qué se necesita hoy'),
              ),
            ),
          )
        else
          Supplies(ready: ready),
        const SectionTitle('Cosas para alguien'),
        const Text(
          'Las cosas se dejan y se recogen en la iglesia. Quien da no sabe '
          'quién lo recibe, y nadie más ve lo que pides.',
        ),
        const SizedBox(height: 16),
        if (_open == _Form.give)
          GiveForm(onClose: _close)
        else if (_open == _Form.need)
          NeedForm(onClose: _close)
        else if (ready)
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _button(_Form.give, 'Donar algo'),
              _button(_Form.need, 'Pedir algo que necesito', main: false),
            ],
          ),
        const SizedBox(height: 16),
        AsyncSection<AvailableGift>(
          value: catalogue.whenData((all) => all.gifts),
          only: (each) => !mine.contains(each.id),
          empty:
              'Por ahora no hay cosas en la lista. Si necesitas algo, pídelo '
              'igual.',
          onRetry: () => ref.invalidate(catalogueProvider),
          builder: (gifts) => Panel(
            children: [
              for (final each in gifts)
                _GiftTile(key: ValueKey(each.id), gift: each, ready: ready),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const SectionTitle('Préstamos'),
        const Text(
          'Quien presta pone las condiciones y decide. Los dos confirman la '
          'entrega y la devolución.',
        ),
        const SizedBox(height: 16),
        if (_open == _Form.lend)
          ThingForm(onClose: _close)
        else if (ready)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _button(_Form.lend, 'Prestar algo'),
          ),
        const SizedBox(height: 16),
        AsyncSection<AvailableThing>(
          value: catalogue.whenData((all) => all.things),
          empty: 'Por ahora nadie presta nada. Puedes ser la primera persona.',
          onRetry: () => ref.invalidate(catalogueProvider),
          builder: (things) => Panel(
            children: [
              for (final each in things)
                _ThingTile(key: ValueKey(each.id), thing: each, ready: ready),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'La iglesia no garantiza el estado de las cosas ni responde por '
          'daños.',
        ),
      ],
    );
  }
}

class _GiftTile extends StatefulWidget {
  const _GiftTile({super.key, required this.gift, required this.ready});

  final AvailableGift gift;
  final bool ready;

  @override
  State<_GiftTile> createState() => _GiftTileState();
}

class _GiftTileState extends State<_GiftTile> {
  bool _asked = false;

  Future<void> _ask() async {
    await changeSharing(context, (sharing) => sharing.askFor(widget.gift.id));
    if (mounted) setState(() => _asked = true);
  }

  @override
  Widget build(BuildContext context) => SharingBlock(
    title: widget.gift.title,
    facts: [
      widget.gift.details,
      if (_asked)
        'Listo. Un pastor o la secretaría te responde, y solo ellos lo ven.',
    ],
    actions: [
      if (widget.ready && !_asked)
        ActionButton(label: 'Lo necesito', onPressed: _ask),
    ],
  );
}

class _ThingTile extends StatefulWidget {
  const _ThingTile({super.key, required this.thing, required this.ready});

  final AvailableThing thing;
  final bool ready;

  @override
  State<_ThingTile> createState() => _ThingTileState();
}

class _ThingTileState extends State<_ThingTile> {
  bool _asking = false;

  @override
  Widget build(BuildContext context) {
    final thing = widget.thing;
    return SharingBlock(
      title: thing.title,
      standing: thing.mine ? 'Es tuyo' : 'Lo presta ${thing.owner}',
      facts: [
        thing.details,
        'Condiciones: ${thing.conditions}',
        if (thing.taken.isNotEmpty)
          'Ocupado: ${thing.taken.map(describeDays).join('; ')}',
      ],
      actions: [
        if (_asking)
          BorrowForm(
            thing: thing,
            onClose: () {
              if (mounted) setState(() => _asking = false);
            },
          )
        else if (widget.ready && !thing.mine)
          OutlinedButton(
            onPressed: () => setState(() => _asking = true),
            child: const Text('Pedir prestado'),
          ),
      ],
    );
  }
}
