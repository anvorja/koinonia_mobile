import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/home_offer.dart';
import '../home_labels.dart';
import '../providers/homes_providers.dart';

/// Homes for meetings. A pastor approves each one, without its address.
class HomeDeskPage extends StatelessWidget {
  const HomeDeskPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.homes.label,
    allowed: OfficeWork.homes.isFor,
    builder: (_) => const _Desk(),
  );
}

class _Desk extends ConsumerWidget {
  const _Desk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(homeDeskProvider);
    final decides = value.value?.decides ?? false;
    return SubPage(
      title: OfficeWork.homes.label,
      description:
          'Personas que ofrecen su casa para reuniones. Un pastor aprueba cada '
          'una. Aquí no está la dirección.',
      onRefresh: () async => ref.invalidate(homeDeskProvider),
      children: [
        if (value.hasValue && !decides) ...[
          const Text('Puedes verlas. Aprobarlas le corresponde a un pastor.'),
          const SizedBox(height: 16),
        ],
        AsyncSection<OfferedHome>(
          value: value.whenData((desk) => desk.homes),
          empty: 'Nadie ha ofrecido su casa todavía.',
          onRetry: () => ref.invalidate(homeDeskProvider),
          builder: (homes) => Panel(
            children: [
              for (final home in homes)
                _Home(
                  key: ValueKey('${home.id}-${home.offer.version}'),
                  home: home,
                  decides: decides,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({super.key, required this.home, required this.decides});

  final OfferedHome home;
  final bool decides;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offer = home.offer;
    final waiting = offer.status == HomeStatus.waiting;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            home.host ?? 'Alguien sin nombre',
            style: theme.textTheme.titleMedium,
          ),
          Text(
            '${switch (offer.status) {
              HomeStatus.waiting => 'Por revisar',
              HomeStatus.approved => 'Aprobada',
              HomeStatus.returned => 'No aprobada',
            }}${offer.paused ? ', en pausa' : ''}',
            style: theme.textTheme.labelLarge,
          ),
          Text(home.area ?? 'Todavía no sabemos en qué barrio queda'),
          for (final line in describeHome(offer.terms)) Text(line),
          Text(
            'La ofreció el ${formatDate(toChurchTime(offer.createdAt))}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (offer.note case final note?) Text('Le respondieron: $note'),
          if (home.own)
            const Text('La tuya la debe revisar otro pastor.')
          else if (decides && offer.status != HomeStatus.returned) ...[
            if (waiting)
              ActionButton(
                label: 'Aprobar',
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.go,
                  foregroundColor: AppTheme.onGo,
                ),
                onPressed: () =>
                    changeHomes(context, (homes) => homes.approve(home)),
              ),
            TextAction(
              label: waiting ? 'No aprobar' : 'Quitar la aprobación',
              removes: true,
              field: '¿Por qué?',
              help: 'Lo leerá quien ofrece la casa.',
              maxLength: 300,
              send: 'Confirmar',
              onSend: (reason) =>
                  changeHomes(context, (homes) => homes.giveBack(home, reason)),
            ),
          ],
        ],
      ),
    );
  }
}
