import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/care.dart';
import '../providers/care_providers.dart';
import '../widgets/case_tile.dart';

class CareDeskPage extends StatelessWidget {
  const CareDeskPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.care.label,
    allowed: OfficeWork.care.isFor,
    builder: (_) => const _Desk(),
  );
}

class _Desk extends ConsumerWidget {
  const _Desk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desk = ref.watch(careDeskProvider);
    final reported = ref.watch(careIncidentsProvider);
    // The reviewed ones are read on the web.
    final incidents = (reported.value ?? const []).where(
      (each) => each.outcome == null,
    );
    final cases = desk.value?.cases ?? const [];
    Widget panel(Iterable<CareCase> some) => Panel(
      children: [
        for (final each in some)
          CaseTile(
            key: ValueKey((each.id, each.version, each.visit?.state)),
            care: each,
            desk: desk.requireValue,
          ),
      ],
    );
    final mine = cases.where((each) => each.mine);
    final others = cases.where((each) => !each.mine && !each.waiting);
    return SubPage(
      title: OfficeWork.care.label,
      description:
          'Personas que necesitan compañía o ayuda en su casa. No escribas '
          'diagnósticos ni compartas estos casos.',
      onRefresh: () async => ref
        ..invalidate(careDeskProvider)
        ..invalidate(careIncidentsProvider),
      children: [
        if (reported.hasError && !reported.hasValue && !reported.isLoading) ...[
          const SectionTitle('Algo salió mal'),
          ErrorNotice(
            error: reported.error!,
            onRetry: () => ref.invalidate(careIncidentsProvider),
          ),
          const SizedBox(height: 28),
        ],
        if (incidents.isNotEmpty) ...[
          const SectionTitle('Algo salió mal'),
          Panel(
            children: [
              for (final each in incidents)
                _Incident(key: ValueKey(each.id), incident: each),
            ],
          ),
          const SizedBox(height: 28),
        ],
        const SectionTitle('Esperan a alguien'),
        AsyncSection<CareCase>(
          value: desk.whenData((desk) => desk.cases),
          only: (each) => each.waiting,
          empty: 'Nadie está esperando.',
          onRetry: () => ref.invalidate(careDeskProvider),
          builder: panel,
        ),
        if (mine.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionTitle('Los llevas tú'),
          panel(mine),
        ],
        if (others.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionTitle('Los lleva alguien más'),
          panel(others),
        ],
      ],
    );
  }
}

class _Incident extends StatelessWidget {
  const _Incident({super.key, required this.incident});

  final CareIncident incident;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final CareIncident(:person, :about, :text, :reporter, :createdAt) =
        incident;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('En la casa de $person', style: theme.textTheme.titleMedium),
          if (about != null)
            Text('Sobre $about', style: theme.textTheme.labelLarge),
          Text('«$text»'),
          Text(
            'Lo contó $reporter el ${formatDate(toChurchTime(createdAt))}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          TextAction(
            label: 'Escribir qué se hizo',
            field: 'Qué se hizo',
            help: about == null
                ? 'Lo leen los pastores y el equipo de protección.'
                : 'Mientras no lo cierres, $about no puede ir a ninguna casa.',
            send: 'Guardar y cerrar',
            onSend: (outcome) =>
                changeCare(context, (care) => care.review(incident, outcome)),
          ),
        ],
      ),
    );
  }
}
