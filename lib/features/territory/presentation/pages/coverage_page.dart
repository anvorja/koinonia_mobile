import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/territory.dart';
import '../providers/territory_providers.dart';

/// Where groups are missing. Only numbers, never who waits.
class CoveragePage extends StatelessWidget {
  const CoveragePage({super.key});

  static const title = 'Dónde faltan grupos';

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: title,
    allowed: (account) => account.seesCoverage,
    builder: (_) => const _Coverage(),
  );
}

class _Coverage extends ConsumerWidget {
  const _Coverage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(territorialSummaryProvider);
    void again() => ref.invalidate(territorialSummaryProvider);
    return SubPage(
      title: CoveragePage.title,
      description:
          'Cuántas personas esperan un grupo en cada barrio, sin nombres. Es '
          'una señal para ir y mirar: los grupos los abre la iglesia.',
      onRefresh: () async => again(),
      children: switch (value) {
        AsyncValue(value: final summary?) => _found(context, summary),
        AsyncValue(error: final error?, isLoading: false) => [
          ErrorNotice(error: error, onRetry: again),
        ],
        _ => const [LoadingNotice()],
      },
    );
  }

  static List<Widget> _found(BuildContext context, TerritorialSummary summary) {
    final needed = summary.needed;
    final muted = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return [
      Text(_reach(summary)),
      if (summary.areas.isEmpty && summary.ownAreas != 0)
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Text(
            'Todavía nadie espera un grupo en estos barrios, ni hay grupos en '
            'ellos.',
          ),
        ),
      for (final (state, title, meaning) in [
        (
          CoverageState.needsGroup,
          'Falta un grupo',
          'Esperan $needed personas o más y no caben en los grupos del barrio '
              'ni en los de los vecinos.',
        ),
        (
          CoverageState.covered,
          'Hay cupos cerca',
          'Esperan $needed o más, pero caben en los grupos que ya hay. '
              'Conviene contarles que existen.',
        ),
        (CoverageState.few, 'Pocas personas', 'Esperan menos de $needed.'),
      ])
        if (summary.areas.any((area) => area.state == state)) ...[
          const SizedBox(height: 28),
          SectionTitle(title),
          Text(meaning, style: muted),
          const SizedBox(height: 12),
          Panel(
            children: [
              for (final area in summary.areas)
                if (area.state == state) _AreaRow(area),
            ],
          ),
        ],
      if (summary.unplaced case final unplaced?) ...[
        const SizedBox(height: 28),
        const SectionTitle('Sin contar en ningún barrio'),
        Panel(
          children: [
            _Row('No sabemos su barrio', _waiting(summary.unknown)),
            _Row('Viven fuera de Cali', _waiting(summary.outside)),
            _Row(
              'Grupos sin barrio en el mapa',
              unplaced.isEmpty
                  ? 'Ninguno'
                  : '${unplaced.join(', ')}. Su líder puede elegir el barrio de '
                        'la lista en «Cambiar».',
            ),
          ],
        ),
      ],
      const SizedBox(height: 20),
      Text(
        'Mapa: ${summary.source} Calculado el '
        '${formatDate(summary.at.toLocal())}, ${formatTime(summary.at)}',
        style: muted,
      ),
    ];
  }

  static String _reach(TerritorialSummary summary) {
    if (summary.ownAreas == 0) {
      return 'Tu sector todavía no tiene barrios. Pídele a un pastor que los '
          'elija en la web.';
    }
    final where = summary.wholeCity
        ? 'Toda la ciudad'
        : summary.sectors.join(', ');
    return switch (summary.interested) {
      null =>
        '$where. Algunas personas esperan en barrios donde son menos de 5. No '
            'damos esos números, ni el total, para que nadie adivine quiénes '
            'son.',
      0 => '$where. Nadie espera un grupo.',
      final people =>
        '$where. Esperan $people personas. Donde son menos de 5 no damos el '
            'número, para que nadie adivine quiénes son.',
    };
  }
}

String _count(int many, String one) => '$many ${many == 1 ? one : '${one}s'}';

/// A hidden number is never zero.
String _waiting(int? people) => switch (people) {
  null => 'Menos de 5 esperan',
  0 => 'Nadie espera',
  final many => '$many esperan',
};

class _AreaRow extends StatelessWidget {
  const _AreaRow(this.area);

  final Coverage area;

  @override
  Widget build(BuildContext context) {
    final comuna = area.comuna;
    final groups = area.groups == 0
        ? 'Sin grupos'
        : '${_count(area.groups, 'grupo')} con ${_count(area.free, 'cupo')}';
    return _Row(
      comuna == null || area.name.contains('(')
          ? area.name
          : '${area.name}, comuna ${int.parse(comuna)}',
      '${_waiting(area.interested)}. $groups. '
      '${_count(area.near, 'cupo')} en barrios vecinos.',
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.title, this.text);

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
