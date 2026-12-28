import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_report.dart';
import '../providers/office_providers.dart';
import '../widgets/attend_report.dart';
import '../widgets/office_gate.dart';

/// Without pulling to refresh: each reading is recorded.
class OfficeReportPage extends StatelessWidget {
  const OfficeReportPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Denuncia',
    allowed: (account) => account.attendsReports,
    builder: (_) => _Found(id: id),
  );
}

class _Found extends ConsumerWidget {
  const _Found({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final found = ref.watch(officeReportProvider(id));
    return SubPage(
      title: 'Denuncia',
      children: [
        if (found.value case final report?) ...[
          if (report.listed.urgent && !report.listed.isClosed)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusTag('Urgente'),
              ),
            ),
          SectionTitle(report.listed.category.label),
          Text(report.description),
          const SizedBox(height: 20),
          _Facts(report: report),
          const SizedBox(height: 28),
          AttendReport(report: report),
          const SizedBox(height: 28),
          const SectionTitle('Qué se ha hecho'),
          if (report.steps.isEmpty)
            const Text('Todavía nada.')
          else
            Panel(
              children: [for (final step in report.steps) _Step(step: step)],
            ),
        ] else if (found.hasError && !found.isLoading)
          ErrorNotice(
            error: found.error!,
            onRetry: () => ref.invalidate(officeReportProvider(id)),
          )
        else
          const LoadingNotice(),
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.report});

  final OfficeReport report;

  static String? _person(ReportPerson? who) =>
      who == null ? null : '${who.name}, código ${who.code}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final listed = report.listed;
    // The one who attends it has the account below, with what can be done.
    final attending = report.mine && !listed.isClosed;
    final facts = {
      'Estado': listed.status.label,
      'A cargo de': listed.responsible,
      'Terminó así': listed.outcome?.label,
      'De quién habla': report.person,
      'Talento denunciado': report.talent,
      'Cuenta denunciada': attending ? null : _person(listed.account),
      'Quién la envió': _person(report.reporter),
      'Quién puede leerla': report.avoid.label,
      'Enviada': formatDate(toChurchTime(listed.sentAt)),
    };
    return Panel(
      children: [
        for (final MapEntry(:key, :value) in facts.entries)
          if (value != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    key,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(value, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.step});

  final ReportStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            [step.label, ?step.by].join(', '),
            style: theme.textTheme.titleMedium,
          ),
          if (step.note case final note?) Text(note),
          Text(
            '${formatDate(toChurchTime(step.at))}, ${formatTime(step.at)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
