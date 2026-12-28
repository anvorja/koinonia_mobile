import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_report.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';

class OfficeReportsPage extends StatelessWidget {
  const OfficeReportsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Denuncias',
    allowed: (account) => account.attendsReports,
    builder: (_) => const _Reports(),
  );
}

class _Reports extends ConsumerStatefulWidget {
  const _Reports();

  @override
  ConsumerState<_Reports> createState() => _ReportsState();
}

class _ReportsState extends ConsumerState<_Reports> {
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SubPage(
      title: 'Denuncias',
      description: 'Las urgentes van primero y después la más antigua.',
      onRefresh: () async => ref.invalidate(officeReportsProvider),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final closed in [false, true])
              ChoiceChip(
                label: Text(closed ? 'Terminadas' : 'Pendientes'),
                selected: _closed == closed,
                onSelected: (_) => setState(() => _closed = closed),
              ),
          ],
        ),
        const SizedBox(height: 16),
        AsyncSection<ListedReport>(
          value: ref.watch(officeReportsProvider(_closed)),
          empty: _closed
              ? 'Todavía no hay denuncias terminadas.'
              : 'No hay denuncias pendientes.',
          onRetry: () => ref.invalidate(officeReportsProvider),
          builder: (reports) => Panel(
            children: [for (final report in reports) _Row(report: report)],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'No aparecen las denuncias sobre tu cuenta, las que enviaste tú ni '
          'las que alguien pidió no mostrarle a tu equipo. Abrir una deja '
          'registro.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.report});

  final ListedReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.colorScheme.onSurfaceVariant;
    final state = switch (report) {
      ListedReport(outcome: final outcome?) => outcome.label,
      ListedReport(responsible: final name?) =>
        '${report.status.label}, a cargo de $name',
      _ => 'Nadie se ha hecho cargo',
    };
    return ListTile(
      title: Text.rich(
        TextSpan(
          children: [
            if (report.urgent && !report.isClosed)
              TextSpan(
                text: 'Urgente. ',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            TextSpan(text: report.category.label),
          ],
        ),
        style: theme.textTheme.titleMedium,
      ),
      subtitle: Text(
        '$state\n${formatDate(toChurchTime(report.sentAt))}',
        style: theme.textTheme.bodyMedium?.copyWith(color: quiet),
      ),
      trailing: Icon(Icons.chevron_right, size: 22, color: quiet),
      onTap: () => context.go('/perfil/administracion/denuncias/${report.id}'),
    );
  }
}
