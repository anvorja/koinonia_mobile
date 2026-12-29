import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../groups/presentation/group_labels.dart';
import '../../domain/entities/office_group.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/action_button.dart';
import '../widgets/office_gate.dart';
import '../widgets/text_action.dart';

class OfficeGroupsPage extends StatelessWidget {
  const OfficeGroupsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.groups.label,
    allowed: OfficeWork.groups.isFor,
    builder: (_) => const _Groups(),
  );
}

class _Groups extends ConsumerWidget {
  const _Groups();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: OfficeWork.groups.label,
    description:
        'Al aprobar una, la comunidad ve el grupo sin la dirección, y quien lo '
        'propuso queda como líder.',
    onRefresh: () async => ref
      ..invalidate(waitingGroupsProvider)
      ..invalidate(officialGroupsProvider),
    children: [
      AsyncSection<WaitingGroup>(
        value: ref.watch(waitingGroupsProvider),
        empty: 'No hay propuestas por revisar.',
        onRetry: () => ref.invalidate(waitingGroupsProvider),
        builder: (groups) => Panel(
          children: [
            for (final group in groups)
              _Waiting(
                key: ValueKey('${group.id}-${group.version}'),
                group: group,
              ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const SectionTitle('Grupos de la iglesia'),
      AsyncSection<OfficialGroup>(
        value: ref.watch(officialGroupsProvider),
        empty: 'Todavía no hay grupos aprobados.',
        onRetry: () => ref.invalidate(officialGroupsProvider),
        builder: (groups) => Panel(
          children: [
            for (final group in groups)
              _Official(
                key: ValueKey('${group.id}-${group.version}'),
                group: group,
              ),
          ],
        ),
      ),
    ],
  );
}

class _Waiting extends StatelessWidget {
  const _Waiting({super.key, required this.group});

  final WaitingGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final about = group.about;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(about.name, style: theme.textTheme.titleMedium),
          Text(
            '${about.zone}. ${group.capacity} cupos. ${describeWhen(about)}',
          ),
          Text(about.about),
          Text(
            'Lo propone y lo lideraría ${group.proposer ?? 'alguien sin nombre'}. '
            'Enviado el ${formatDate(toChurchTime(group.sentAt))}',
          ),
          Text(
            group.hostAgreed
                ? 'En casa de ${group.host ?? 'alguien sin nombre'}: '
                      '${group.place}'
                : group.host != null
                ? '${group.host} todavía no confirma que presta su casa'
                : 'Todavía no hay una casa',
          ),
          Text(
            group.neighbors.isEmpty
                ? 'No hay otros grupos en ese barrio.'
                : 'En ese barrio ya hay: ${[for (final each in group.neighbors) '${each.name} (${describeSpots(each.spots).toLowerCase()})'].join(', ')}.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          if (group.own)
            const Text('La tuya la debe revisar otra persona.')
          else ...[
            if (group.hostAgreed)
              ActionButton(
                label: 'Aprobar',
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.go,
                  foregroundColor: AppTheme.onGo,
                ),
                onPressed: () => changeOffice(
                  context,
                  (office) => office.approveGroup(group),
                ),
              ),
            TextAction(
              label: 'Pedir un cambio',
              field: '¿Qué debe cambiar?',
              help: 'Lo leerá quien propuso el grupo.',
              maxLength: 300,
              send: 'Pedir el cambio',
              onSend: (reason) => changeOffice(
                context,
                (office) =>
                    office.refuseGroup(group, GroupRefusal.change, reason),
              ),
            ),
            TextAction(
              label: 'No aprobar',
              removes: true,
              field: '¿Por qué no se aprueba?',
              help: 'Lo leerá quien propuso el grupo.',
              maxLength: 300,
              send: 'No aprobar',
              onSend: (reason) => changeOffice(
                context,
                (office) =>
                    office.refuseGroup(group, GroupRefusal.rejection, reason),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Official extends StatelessWidget {
  const _Official({super.key, required this.group});

  final OfficialGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final about = group.about;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(about.name, style: theme.textTheme.titleMedium),
          if (group.paused) ...[
            const StatusTag('Suspendido'),
            if (group.pausedWhy case final reason?) Text('Motivo: $reason'),
          ],
          Text('${about.zone}. ${describeWhen(about)}'),
          Text(
            '${describeLeaders(group.leaders)}. Han entrado ${group.people} de '
            '${group.capacity}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          TextAction(
            label: 'Cambiar líder',
            code: true,
            message:
                'Quien lidera ahora deja de hacerlo en este momento. Los dos, '
                'y las personas del grupo, reciben un aviso.',
            field: 'Código del nuevo líder',
            help: 'Está en su «Perfil». Pregúntale antes si acepta.',
            maxLength: 8,
            send: 'Sí, cambiar líder',
            onSend: (code) => changeOffice(
              context,
              (office) => office.changeLeader(group, code),
            ),
          ),
          if (!group.paused)
            TextAction(
              label: 'Suspender grupo',
              removes: true,
              message:
                  'La comunidad deja de ver el grupo, y sus personas dejan de '
                  'ver la dirección, hasta que se reactive.',
              field: '¿Por qué se suspende?',
              help: 'Lo leerá el líder.',
              maxLength: 300,
              send: 'Sí, suspender',
              onSend: (reason) => changeOffice(
                context,
                (office) => office.pauseGroup(group, reason),
              ),
            )
          else if (group.own)
            const Text('Tú lideras este grupo: lo debe reactivar otra persona.')
          else
            ActionButton(
              label: 'Reactivar grupo',
              onPressed: () =>
                  changeOffice(context, (office) => office.resumeGroup(group)),
            ),
        ],
      ),
    );
  }
}
