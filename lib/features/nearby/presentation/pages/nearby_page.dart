import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/nearby.dart';
import '../providers/nearby_providers.dart';
import '../widgets/home_picker.dart';
import 'everyone_page.dart';
import '../widgets/nearby_needs.dart';
import '../widgets/neighbour_search.dart';

class NearbyPage extends ConsumerStatefulWidget {
  const NearbyPage({super.key});

  @override
  ConsumerState<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends ConsumerState<NearbyPage> {
  bool _moving = false;

  void _move(bool moving) => setState(() => _moving = moving);

  @override
  Widget build(BuildContext context) {
    // This page stays open in the background: without the account, what it
    // showed goes away. The server decides on its own.
    final account = ref.watch(authControllerProvider).value;
    if (account?.technical ?? false) return const EveryonePage();
    final member = account?.communityAccess == true;
    return SubPage(
      title: 'Cerca de Ti',
      description:
          'Quién de la comunidad vive en tu cuadra, en tu barrio o a pocos '
          'kilómetros.',
      onRefresh: () async => ref
        ..invalidate(ownNearbyProvider)
        ..invalidate(neighboursProvider),
      children: member
          ? _children(ref.watch(ownNearbyProvider))
          : const [NearbyNeeds(need: NearbyNeed.verification)],
    );
  }

  List<Widget> _children(AsyncValue<OwnNearby> value) {
    final own = value.value;
    if (own == null) {
      return [
        value.hasError && !value.isLoading
            ? ErrorNotice(
                error: value.error!,
                onRetry: () => ref.invalidate(ownNearbyProvider),
              )
            : const LoadingNotice(),
      ];
    }
    final home = own.home;
    final need = own.need;
    if (need == NearbyNeed.verification || need == NearbyNeed.consent) {
      return [NearbyNeeds(need: need!)];
    }
    if (home == null || _moving) {
      return [
        HomePicker(
          home: home,
          onDone: () => _move(false),
          onCancel: home == null ? null : () => _move(false),
        ),
        const _About(),
      ];
    }
    return [
      if (need != null)
        NearbyNeeds(need: need)
      else
        // Another home is another search.
        NeighbourSearch(key: ValueKey(home), home: home),
      const _About(),
      const SizedBox(height: 40),
      const SectionTitle('Tu casa'),
      Text(
        need == null
            ? 'En este mapa solo tú la ves. Puedes cambiarla pocas veces al '
                  'mes.'
            : 'Está marcada, y solo tú la ves.',
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          OutlinedButton(
            onPressed: () => _move(true),
            child: const Text('Me mudé'),
          ),
          ConfirmButton(
            removes: true,
            label: 'Quitar mi casa',
            message: 'Dejarás de aparecer en Cerca de Ti y de ver a los demás.',
            confirmLabel: 'Sí, quitar',
            onConfirm: () =>
                changeHome(context, (nearby) => nearby.forgetHome()),
          ),
        ],
      ),
    ];
  }
}

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Text(
        'Nadie ve tu casa ni tu dirección. Los demás ven un punto movido unos '
        '40 metros, a veces más y a veces menos, y quienes viven en el mismo '
        'edificio lo comparten. No usamos tu GPS.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
