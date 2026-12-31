import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/watch_notice.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/ask_to_keep.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../../domain/entities/market.dart';
import '../providers/market_providers.dart';
import '../widgets/ad_form.dart';
import '../widgets/ad_tile.dart';
import '../widgets/own_ad_tile.dart';

class MarketPage extends ConsumerWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(marketProvider);
    void again() => ref.invalidate(marketProvider);
    final watching = ref.watch(watchingProvider);
    return SubPage(
      title: 'Emprendimientos y empleos',
      description:
          'Lo que hace la comunidad y los empleos que conoce. El trato es '
          'entre las personas: la iglesia no cobra ni garantiza la calidad o '
          'el empleo.',
      onRefresh: () async => again(),
      children: switch (reading.value) {
        final market? => [
          const WatchNotice(here: true),
          if (watching)
            const SizedBox.shrink()
          else if (market.needsAdult)
            const Text(
              'Publicar y postularse es para mayores de edad. Si eres adulto, '
              'escribe tu fecha de nacimiento en «Tus datos».',
            )
          else if (market.needsConsent)
            _Permission(market)
          else
            _Mine(market),
          const SizedBox(height: 28),
          _Ads(
            market: market,
            kind: AdKind.business,
            title: 'Emprendimientos',
            empty: 'Todavía no hay emprendimientos publicados.',
            watched: watching,
          ),
          const SizedBox(height: 28),
          _Ads(
            market: market,
            kind: AdKind.job,
            title: 'Empleos',
            empty: 'Por ahora no hay empleos publicados.',
            watched: watching,
          ),
        ],
        null when reading.hasError && !reading.isLoading => [
          ErrorNotice(error: reading.error!, onRetry: again),
        ],
        null => const [LoadingNotice()],
      },
    );
  }
}

class _Permission extends ConsumerWidget {
  const _Permission(this.market);

  final Market market;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final privacy = ref.watch(privacyProvider);
    return switch (privacy.value) {
      final choices? when choices.isGiven(Purpose.personalData) => _Mine(
        market,
      ),
      final choices? => AskToKeep(
        why:
            'Para publicar un anuncio o postularte, primero danos permiso de '
            'guardar tus datos.',
        privacy: choices,
      ),
      null when privacy.hasError && !privacy.isLoading => ErrorNotice(
        error: privacy.error!,
        onRetry: () => ref.invalidate(privacyProvider),
      ),
      null => const LoadingNotice(),
    };
  }
}

class _Mine extends StatefulWidget {
  const _Mine(this.market);

  final Market market;

  @override
  State<_Mine> createState() => _MineState();
}

class _MineState extends State<_Mine> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final Market(:own, :applications) = widget.market;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_writing)
          AdForm(
            onClose: () {
              if (mounted) setState(() => _writing = false);
            },
          )
        else
          OutlinedButton(
            onPressed: () => setState(() => _writing = true),
            child: const Text('Publicar un anuncio'),
          ),
        if (own.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionTitle('Mis anuncios'),
          Panel(
            children: [
              for (final each in own)
                OwnAdTile(key: ValueKey((each.id, each.version)), ad: each),
            ],
          ),
        ],
        if (applications.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionTitle('Mis postulaciones'),
          Panel(
            children: [
              for (final each in applications)
                _Sent(key: ValueKey(each.id), application: each),
            ],
          ),
        ],
      ],
    );
  }
}

class _Sent extends StatelessWidget {
  const _Sent({super.key, required this.application});

  final SentApplication application;

  @override
  Widget build(BuildContext context) => SharingBlock(
    title: application.title,
    standing: switch (application) {
      SentApplication(status: ApplicationState.sent, closed: true) =>
        'El empleo se cerró.',
      SentApplication(status: ApplicationState.sent) =>
        'Todavía no te responden.',
      SentApplication(status: ApplicationState.chosen) =>
        'Le interesa tu postulación.',
      _ => 'Esta vez no seguiste en el proceso.',
    },
    facts: [
      application.employer,
      if (application.reply case final reply?) 'Te escribió: $reply',
      'Escribiste: ${application.message}',
    ],
    actions: [
      ConfirmButton(
        removes: true,
        label: 'Retirar',
        message:
            'Borramos tu postulación, y quien publicó el empleo deja de verla.',
        confirmLabel: 'Sí, retirarla',
        onConfirm: () =>
            changeMarket(context, (market) => market.withdraw(application.id)),
      ),
    ],
  );
}

class _Ads extends StatelessWidget {
  const _Ads({
    required this.market,
    required this.kind,
    required this.title,
    required this.empty,
    required this.watched,
  });

  final Market market;
  final AdKind kind;
  final String title;
  final String empty;

  /// The reader only looks.
  final bool watched;

  @override
  Widget build(BuildContext context) {
    final applied = {for (final each in market.applications) each.jobId};
    final ads = [
      for (final each in market.ads)
        if (each.details.kind == kind) each,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title),
        if (ads.isEmpty)
          Text(empty)
        else
          Panel(
            children: [
              for (final each in ads)
                AdTile(
                  key: ValueKey(each.id),
                  ad: each,
                  applied: applied.contains(each.id),
                  watched: watched,
                  mayApply:
                      !watched && !market.needsAdult && !market.needsConsent,
                ),
            ],
          ),
      ],
    );
  }
}
