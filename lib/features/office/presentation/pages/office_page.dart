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
    final mine = OfficeWork.values.where((work) => work.isFor(account));
    final elsewhere = mine.where((work) => work.page == null);
    return SubPage(
      title: 'Administración',
      description: 'Lo que espera respuesta y lo que puedes cambiar.',
      onRefresh: () async => ref.invalidate(waitingWorkProvider),
      children: [
        if (mine.any((work) => work.page != null))
          Panel(
            children: [
              for (final work in mine)
                if (work.page case final page?)
                  LinkRow(
                    icon: switch (work) {
                      OfficeWork.reports => Icons.shield_outlined,
                      OfficeWork.prayers => Icons.volunteer_activism_outlined,
                      OfficeWork.visits => Icons.door_front_door_outlined,
                      OfficeWork.groups => Icons.groups_outlined,
                      OfficeWork.homes => Icons.house_outlined,
                      OfficeWork.clearances => Icons.verified_user_outlined,
                      OfficeWork.newcomers => Icons.waving_hand_outlined,
                      OfficeWork.care => Icons.home_outlined,
                      OfficeWork.questions => Icons.question_answer_outlined,
                      OfficeWork.market => Icons.storefront_outlined,
                      OfficeWork.learning => Icons.school_outlined,
                      OfficeWork.sharing => Icons.card_giftcard_outlined,
                      OfficeWork.store => Icons.inventory_2_outlined,
                      _ => Icons.how_to_reg_outlined,
                    },
                    title: work.label,
                    text: _waiting(ref, work),
                    onTap: () => context.go('/perfil/administracion/$page'),
                  ),
            ],
          ),
        const SizedBox(height: 28),
        Panel(
          children: [
            if (account.managesPeople)
              LinkRow(
                icon: Icons.manage_accounts_outlined,
                title: 'Personas y roles',
                text: account.closesAccounts
                    ? 'Dar o quitar un rol, suspender o borrar'
                    : account.suspendsPeople
                    ? 'Dar o quitar un rol, suspender o reactivar'
                    : 'Dar o quitar un rol',
                onTap: () => context.go('/perfil/administracion/personas'),
              ),
            if (account.verifiesPeople)
              LinkRow(
                icon: Icons.folder_shared_outlined,
                title: 'Fichas',
                text: 'Buscar a una persona y ver sus datos',
                onTap: () => context.go('/perfil/administracion/fichas'),
              ),
            if (account.approvesGroups)
              LinkRow(
                icon: Icons.add_location_alt_outlined,
                title: 'Planificar grupos',
                text: 'Dónde reunirse con las casas ofrecidas',
                onTap: () => context.go('/perfil/administracion/planificar'),
              ),
            if (account.seesCoverage)
              LinkRow(
                icon: Icons.location_city_outlined,
                title: 'Dónde faltan grupos',
                text: 'Cuántas personas esperan en cada barrio',
                onTap: () => context.go('/perfil/administracion/cobertura'),
              ),
            if (account.seesDistribution)
              LinkRow(
                icon: Icons.bar_chart_outlined,
                title: 'Comunidad por comunas',
                text: 'En qué partes de Cali vive la comunidad',
                onTap: () => context.go('/perfil/administracion/comunas'),
              ),
            if (account.technical)
              LinkRow(
                icon: Icons.tune,
                title: 'Manejar el asistente',
                text: 'Abrirlo o cerrarlo, quién responde y cuánto cuesta',
                onTap: () => context.go('/perfil/administracion/asistente'),
              ),
            if (account.technical)
              LinkRow(
                icon: Icons.backup_outlined,
                title: 'Historial de respaldos',
                text: 'Quién copió los datos y desde dónde',
                onTap: () =>
                    context.go('/perfil/administracion/historial-de-respaldos'),
              ),
            if (account.editsAgenda)
              LinkRow(
                icon: Icons.edit_calendar_outlined,
                title: 'Editar la agenda',
                text: 'Corregir o cancelar un encuentro',
                onTap: () => context.go('/perfil/administracion/agenda'),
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
