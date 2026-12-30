import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/home_offer.dart';
import '../home_labels.dart';
import '../providers/homes_providers.dart';
import '../widgets/home_offer_form.dart';
import '../widgets/need_notice.dart';

/// Someone offers their home for meetings, and stops whenever they want.
class OwnHomePage extends ConsumerWidget {
  const OwnHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(ownHomeProvider);
    return SubPage(
      title: 'Ofrecer mi casa',
      description:
          'Para reuniones de la iglesia. Es voluntario, y puedes pausarla o '
          'retirarla cuando quieras.',
      onRefresh: () async => ref.invalidate(ownHomeProvider),
      children: [
        if (value.value case final own?) ...[
          if (own.need case final need?) NeedNotice(need),
          if (own.offer case final offer?)
            _Offered(
              key: ValueKey(offer.version),
              offer: offer,
              area: own.area,
              ready: own.need == null,
            )
          else if (own.need == null) ...[
            const Text(
              'Un pastor revisa cada casa antes de usarla, y siempre te '
              'preguntamos antes de una reunión. Ahora no pedimos tu '
              'dirección: la escribes solo si aceptas recibir una, y la ven '
              'quienes van.',
            ),
            const SizedBox(height: 24),
            const HomeOfferForm(),
          ],
        ] else if (value.error case final error? when !value.isLoading)
          ErrorNotice(
            error: error,
            onRetry: () => ref.invalidate(ownHomeProvider),
          )
        else
          const LoadingNotice(),
      ],
    );
  }
}

class _Offered extends StatefulWidget {
  const _Offered({
    super.key,
    required this.offer,
    required this.area,
    required this.ready,
  });

  final HomeOffer offer;
  final String? area;

  /// They may change what they offer.
  final bool ready;

  @override
  State<_Offered> createState() => _OfferedState();
}

class _OfferedState extends State<_Offered> with Attempt {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    if (_editing) {
      return HomeOfferForm(
        offer: offer,
        onClose: () => setState(() => _editing = false),
      );
    }
    final theme = Theme.of(context);
    return Panel(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                offer.paused
                    ? 'Tu casa está en pausa'
                    : switch (offer.status) {
                        HomeStatus.waiting => 'Un pastor la está revisando',
                        HomeStatus.approved => 'Tu casa está aprobada',
                        HomeStatus.returned =>
                          'Un pastor no la aprobó por ahora',
                      },
                style: theme.textTheme.titleMedium,
              ),
              if (offer.paused)
                const Text(
                  'Nadie te va a proponer reuniones hasta que la actives.',
                )
              else if (offer.status == HomeStatus.approved)
                const Text('Antes de cada reunión te preguntamos. Tú decides.'),
              if (offer.note case final note?)
                Text(
                  'Te escribieron: «$note». Puedes cambiarla y la revisan de '
                  'nuevo.',
                ),
              for (final line in describeHome(offer.terms, own: true))
                Text(line),
              Text(
                widget.area == null
                    ? 'No sabemos en qué barrio queda. Marca tu casa en «Cerca '
                          'de Ti» para que te propongan reuniones cercanas.'
                    : 'Los pastores ven tu nombre y tu barrio: ${widget.area}. '
                          'No ven tu dirección.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (error case final error?) FormError(error),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (widget.ready)
                    OutlinedButton(
                      onPressed: () => setState(() => _editing = true),
                      child: const Text('Cambiar'),
                    ),
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () => attempt(
                            () => changeHomes(
                              context,
                              (homes) =>
                                  homes.pause(offer, stop: !offer.paused),
                            ),
                          ),
                    child: Text(offer.paused ? 'Activar' : 'Pausar'),
                  ),
                  ConfirmButton(
                    removes: true,
                    label: 'Retirar mi casa',
                    message:
                        'Borramos lo que escribiste. No tienes que explicar '
                        'por qué, y puedes ofrecerla de nuevo cuando quieras.',
                    confirmLabel: 'Sí, retirarla',
                    onConfirm: () =>
                        changeHomes(context, (homes) => homes.withdraw()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
