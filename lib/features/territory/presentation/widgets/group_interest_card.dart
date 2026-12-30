import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/territory.dart';
import '../providers/territory_providers.dart';

/// For who finds no group near their home. It asks for nothing else than the
/// wish.
class GroupInterestCard extends ConsumerStatefulWidget {
  const GroupInterestCard({super.key});

  @override
  ConsumerState<GroupInterestCard> createState() => _GroupInterestCardState();
}

class _GroupInterestCardState extends ConsumerState<GroupInterestCard>
    with Attempt {
  Future<void> _change({
    required bool wanted,
    bool near = false,
    bool stepFree = false,
  }) => attempt(() async {
    final territory = ref.read(territoryRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await (wanted
          ? territory.want(near: near, stepFree: stepFree)
          : territory.stopWanting());
    } finally {
      container.invalidate(groupInterestProvider);
    }
  });

  @override
  Widget build(BuildContext context) {
    final interest = ref.watch(groupInterestProvider).value;
    if (interest == null) return const SizedBox.shrink();
    final since = interest.since;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            since == null
                ? '¿No hay uno cerca?'
                : 'Esperas un grupo cerca de tu casa',
            style: theme.textTheme.titleMedium,
          ),
          if (since == null)
            const Text(
              'Pídelo y te contamos en tu barrio. Los pastores y el coordinador '
              'de tu sector ven solo cuántas personas esperan, nunca tu nombre.',
            )
          else ...[
            Text(
              'Lo pediste el ${formatDate(since.toLocal())}. La iglesia decide '
              'si abre uno. Mientras tanto, puedes entrar a cualquiera de la '
              'lista.',
            ),
            if (interest.area case final area?) _Area(area),
            CheckField(
              label: 'Necesito un lugar cerca de mi casa',
              value: interest.near,
              onChanged: (near) => _change(
                wanted: true,
                near: near,
                stepFree: interest.stepFree,
              ),
            ),
            CheckField(
              label: 'Necesito un lugar sin escaleras',
              value: interest.stepFree,
              onChanged: (stepFree) => _change(
                wanted: true,
                near: interest.near,
                stepFree: stepFree,
              ),
            ),
          ],
          if (error case final error?) FormError(error),
          if (since == null)
            FilledButton(
              onPressed: busy ? null : () => _change(wanted: true),
              child: const Text('Quiero un grupo cerca de mi casa'),
            )
          else
            OutlinedButton(
              onPressed: busy ? null : () => _change(wanted: false),
              child: const Text('Ya no lo necesito'),
            ),
        ],
      ),
    );
  }
}

class _Area extends StatelessWidget {
  const _Area(this.area);

  final OwnArea area;

  @override
  Widget build(BuildContext context) => switch (area.known) {
    KnownArea.area => Text('Te contamos en ${area.name}.'),
    KnownArea.outside => const Text(
      'Vives fuera de Cali. Te contamos aparte de los barrios.',
    ),
    KnownArea.no => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        const Text(
          'No sabemos en qué barrio contarte. Marca tu casa en «Cerca de Ti» o '
          'elige tu barrio en «Tus datos».',
        ),
        OutlinedButton(
          onPressed: () => context.go('/perfil/datos'),
          child: const Text('Ir a Tus datos'),
        ),
      ],
    ),
  };
}
