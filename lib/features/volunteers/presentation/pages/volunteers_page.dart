import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/watch_notice.dart';
import '../../domain/entities/volunteering.dart';
import '../providers/volunteers_providers.dart';
import '../widgets/need_notice.dart';
import '../widgets/service_tile.dart';

class VolunteersPage extends ConsumerWidget {
  const VolunteersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(volunteerBoardProvider);
    final need = value.value?.need;
    final watching = ref.watch(watchingProvider);
    final cleared = value.value?.cleared ?? const <OwnClearance>[];
    final organizes =
        ref.watch(authControllerProvider).value?.organizesService == true;
    return SubPage(
      title: 'Voluntariado',
      description:
          'Lo que hace falta en los ministerios de la iglesia. Te ofreces y '
          'quien lidera te responde.',
      onRefresh: () async => ref.invalidate(volunteerBoardProvider),
      children: [
        WatchNotice(
          desk: organizes
              ? (path: '/inicio/voluntariado/pedir', label: 'Pedir voluntarios')
              : null,
        ),
        if (organizes && !watching) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () => context.go('/inicio/voluntariado/pedir'),
              child: const Text('Pedir voluntarios'),
            ),
          ),
          const SizedBox(height: 24),
        ],
        if (need != null && !watching) VolunteerNeedNotice(need),
        AsyncSection<Service>(
          value: value.whenData((board) => board.services),
          empty: 'Por ahora ningún ministerio está pidiendo ayuda.',
          onRetry: () => ref.invalidate(volunteerBoardProvider),
          // What this person already has goes first.
          builder: (services) => Panel(
            children: [
              for (final own in [true, false])
                for (final service in services)
                  if ((service.status != null) == own)
                    ServiceTile(
                      key: ValueKey(service.id),
                      service: service,
                      ready: need == null && !watching,
                    ),
            ],
          ),
        ),
        if (cleared.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionTitle('Tus autorizaciones'),
          const Text(
            'Tareas delicadas que un pastor te permite hacer, y lo que '
            'escribió al autorizarte.',
          ),
          const SizedBox(height: 12),
          Panel(
            children: [for (final clearance in cleared) _Clearance(clearance)],
          ),
        ],
      ],
    );
  }
}

class _Clearance extends StatelessWidget {
  const _Clearance(this.clearance);

  final OwnClearance clearance;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppTheme.blockPadding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          clearance.risk.label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(clearance.basis),
        Text('Hasta el ${formatDate(clearance.until)}'),
      ],
    ),
  );
}
