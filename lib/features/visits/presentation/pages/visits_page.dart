import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/visit.dart';
import '../providers/visits_providers.dart';
import '../widgets/address_reader.dart';
import '../widgets/own_visit_section.dart';

class VisitsPage extends ConsumerWidget {
  const VisitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This page stays open in the background: without the account, what it
    // showed goes away.
    if (ref.watch(authControllerProvider).value == null) {
      return const SubPage(
        title: 'Visitas',
        children: [Text('Ingresa para pedir una visita.')],
      );
    }
    final assigned = ref.watch(assignedVisitsProvider);
    final visits = assigned.value ?? const [];
    return SubPage(
      title: 'Visitas',
      onRefresh: () async => ref
        ..invalidate(assignedVisitsProvider)
        ..invalidate(ownVisitProvider),
      children: [
        if (assigned.hasError && !assigned.hasValue && !assigned.isLoading) ...[
          ErrorNotice(
            error: assigned.error!,
            onRetry: () => ref.invalidate(assignedVisitsProvider),
          ),
          const SizedBox(height: 40),
        ],
        if (visits.isNotEmpty) ...[
          const SectionTitle('Personas que vas a visitar'),
          Panel(
            children: [
              for (final visit in visits)
                _Assigned(key: ValueKey(visit.id), visit: visit),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Queda registro de cada vez que abres una dirección. No la copies '
            'ni la compartas.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 40),
        ],
        const OwnVisitSection(),
      ],
    );
  }
}

class _Assigned extends ConsumerWidget {
  const _Assigned({super.key, required this.visit});

  final AssignedVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(visit.name, style: theme.textTheme.titleMedium),
              Text(
                'Pedida el ${formatDate(toChurchTime(visit.askedAt))}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          AddressReader(
            read: () => ref.read(visitsRepositoryProvider).address(visit.id),
          ),
          ConfirmButton(
            label: 'Ya la visité',
            message: 'La visita se cierra y dejas de ver la dirección.',
            confirmLabel: 'Sí, ya la visité',
            onConfirm: () =>
                changeVisits(context, (visits) => visits.finish(visit.id)),
          ),
        ],
      ),
    );
  }
}
