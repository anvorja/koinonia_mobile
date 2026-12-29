import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../learning/presentation/widgets/learning_words.dart'
    show reviewedByOther;
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock, goStyle;
import '../../domain/entities/market.dart';
import '../providers/market_providers.dart';
import '../widgets/market_words.dart';

class MarketDeskPage extends StatelessWidget {
  const MarketDeskPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.market.label,
    allowed: OfficeWork.market.isFor,
    builder: (_) => const _Desk(),
  );
}

class _Desk extends ConsumerWidget {
  const _Desk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(marketBoardProvider);
    void again() => ref.invalidate(marketBoardProvider);
    return SubPage(
      title: OfficeWork.market.label,
      description:
          'Comprueba que no pidan dinero, que no muestren la dirección de una '
          'casa y que no ofrezcan préstamos, inversiones, ventas en pirámide, '
          'apuestas, alcohol, armas ni medicinas.',
      onRefresh: () async => again(),
      children: switch (reading.value) {
        final board? => [
          ..._list(
            'Por revisar',
            'No hay nada por revisar.',
            board.where((each) => each.waiting),
          ),
          ..._list(
            'Publicados',
            'Todavía no hay nada publicado.',
            board.where((each) => !each.waiting),
          ),
        ],
        null when reading.hasError && !reading.isLoading => [
          ErrorNotice(error: reading.error!, onRetry: again),
        ],
        null => const [LoadingNotice()],
      },
    );
  }

  List<Widget> _list(String title, String empty, Iterable<ReviewedAd> ads) => [
    SectionTitle(title),
    if (ads.isEmpty)
      Text(empty)
    else
      Panel(
        children: [
          for (final each in ads)
            _Reviewed(
              key: ValueKey((each.ad.id, each.version)),
              reviewed: each,
            ),
        ],
      ),
    const SizedBox(height: 28),
  ];
}

class _Reviewed extends StatelessWidget {
  const _Reviewed({super.key, required this.reviewed});

  final ReviewedAd reviewed;

  @override
  Widget build(BuildContext context) {
    final ReviewedAd(:ad, :waiting, :applications, :own) = reviewed;
    return SharingBlock(
      title:
          '${ad.details.isJob ? 'Empleo' : 'Emprendimiento'}: '
          '${ad.details.title}',
      standing: 'Lo envió ${ad.owner}.',
      facts: [
        ...adFacts(ad.details),
        if (applications > 0) countApplications(applications),
        if (own) reviewedByOther,
      ],
      actions: [
        if (!own) ...[
          if (waiting)
            ActionButton(
              label: 'Publicar',
              style: goStyle(),
              onPressed: () =>
                  changeMarket(context, (market) => market.publish(reviewed)),
            ),
          TextAction(
            removes: !waiting,
            label: waiting ? 'No publicar' : 'Retirar',
            field: waiting ? 'Por qué no se publica' : 'Por qué se retira',
            help: 'Lo lee quien envió el anuncio.',
            maxLength: 300,
            send: 'Enviar',
            onSend: (reason) => changeMarket(
              context,
              (market) => market.refuse(reviewed, reason),
            ),
          ),
        ],
      ],
    );
  }
}
