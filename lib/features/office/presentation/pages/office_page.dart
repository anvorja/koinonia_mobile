import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/domain/entities/account.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';

/// What waits for an answer of the church, and what can be solved from here.
class OfficePage extends ConsumerWidget {
  const OfficePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => OfficeGate(
    title: 'Administración',
    allowed: (account) => account.opensOffice,
    builder: (account) => _Panel(account: account),
  );
}

class _Panel extends ConsumerWidget {
  const _Panel({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elsewhere = OfficeWork.values.where(
      (work) => work != OfficeWork.reports && work.isFor(account),
    );
    return SubPage(
      title: 'Administración',
      description: 'Lo que espera una respuesta de la iglesia.',
      onRefresh: () async => ref.invalidate(waitingWorkProvider),
      children: [
        Panel(
          children: [
            if (account.attendsReports)
              LinkRow(
                icon: Icons.shield_outlined,
                title: OfficeWork.reports.label,
                text: _waiting(ref, OfficeWork.reports),
                onTap: () => context.go('/perfil/administracion/denuncias'),
              ),
            if (account.suspendsPeople)
              LinkRow(
                icon: Icons.person_off_outlined,
                title: 'Suspender o reactivar',
                text: 'Quitarle el acceso a una cuenta o devolvérselo',
                onTap: () => context.go('/perfil/administracion/personas'),
              ),
          ],
        ),
        if (elsewhere.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionTitle('Por ahora, desde la web'),
          Panel(
            children: [
              for (final work in elsewhere)
                ListTile(
                  title: Text(
                    work.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    _waiting(ref, work),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  static String _waiting(WidgetRef ref, OfficeWork work) {
    final waiting = ref.watch(waitingWorkProvider(work));
    return switch (waiting) {
      AsyncValue(value: 0) => 'Todo está al día',
      AsyncValue(value: 1) => '1 por atender',
      AsyncValue(value: final count?) => '$count por atender',
      AsyncValue(hasError: true, isLoading: false) => 'No pudimos contar',
      _ => 'Contando…',
    };
  }
}
