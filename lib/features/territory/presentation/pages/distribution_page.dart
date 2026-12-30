import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/territory.dart';
import '../count_of.dart';
import '../providers/territory_providers.dart';

/// How many people live in each part of the city. Never who they are.
class DistributionPage extends StatelessWidget {
  const DistributionPage({super.key});

  static const title = 'Comunidad por comunas';

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: title,
    allowed: (account) => account.seesDistribution,
    builder: (_) => const _Distribution(),
  );
}

class _Distribution extends ConsumerWidget {
  const _Distribution();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(distributionProvider);
    void again() => ref.invalidate(distributionProvider);
    return SubPage(
      title: DistributionPage.title,
      description:
          'En qué partes de Cali vive la comunidad y si allí hay grupos en '
          'hogares. Son cantidades, sin nombres.',
      onRefresh: () async => again(),
      children: switch (value) {
        AsyncValue(value: final found?) => _found(context, found),
        AsyncValue(error: final error?, isLoading: false) => [
          ErrorNotice(error: error, onRetry: again),
        ],
        _ => const [LoadingNotice()],
      },
    );
  }

  static List<Widget> _found(BuildContext context, Distribution found) {
    final Distribution(:minimum, :comunas) = found;
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final most = comunas.fold(1, (most, each) => max(most, each.people ?? 0));
    return [
      Text(switch (found.total) {
        null =>
          'En algunas comunas hay menos de $minimum personas. No damos esos '
              'números, ni el total, para que nadie adivine quiénes son.',
        0 => 'Nadie ha aceptado aparecer todavía.',
        final total =>
          'Se cuentan $total personas. Donde son menos de $minimum no damos el '
              'número, para que nadie adivine quiénes son.',
      }),
      const SizedBox(height: 12),
      Text(
        'Solo contamos a quienes aceptaron aparecer en «Cerca de Ti» y '
        'marcaron su casa. La comunidad es más grande que estos números.',
        style: muted,
      ),
      const SizedBox(height: 20),
      if (comunas.isNotEmpty)
        Panel(
          children: [
            for (final each in comunas)
              _ComunaRow(comuna: each, most: most, minimum: minimum),
          ],
        ),
      if (found.outside != 0) ...[
        const SizedBox(height: 16),
        Text(
          'Fuera de Cali: ${found.outside ?? 'menos de $minimum'} personas.',
        ),
      ],
      const SizedBox(height: 20),
      Text(
        'Mapa: ${found.source} Contado el '
        '${formatDate(found.at.toLocal())}, ${formatTime(found.at)}',
        style: muted,
      ),
    ];
  }
}

class _ComunaRow extends StatelessWidget {
  const _ComunaRow({
    required this.comuna,
    required this.most,
    required this.minimum,
  });

  final Comuna comuna;

  /// People in the comuna that has more, whose bar is the longest.
  final int most;
  final int minimum;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final people = comuna.people;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            children: [
              Text(comuna.name, style: theme.textTheme.titleMedium),
              Text(
                switch (people) {
                  null => 'Menos de $minimum personas',
                  0 => 'Nadie todavía',
                  final many => '$many personas',
                },
                style: (people ?? 0) == 0 ? muted : theme.textTheme.titleMedium,
              ),
            ],
          ),
          if (people != null && people > 0)
            FractionallySizedBox(
              widthFactor: people / most,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                ),
              ),
            ),
          Text(
            comuna.groups == 0
                ? 'Sin grupos que reciban personas.'
                : comuna.free == 0
                ? '${countOf(comuna.groups, 'grupo')}, sin cupos libres.'
                : '${countOf(comuna.groups, 'grupo')} con '
                      '${countOf(comuna.free, 'cupo')}.',
            style: muted,
          ),
        ],
      ),
    );
  }
}
