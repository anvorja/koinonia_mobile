import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/safety_report.dart';
import '../providers/safety_providers.dart';
import '../widgets/blocked_tile.dart';

class SafetyPage extends ConsumerWidget {
  const SafetyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: 'Seguridad',
    description:
        'Cuéntale a la iglesia lo que te preocupa y decide a quién mantener '
        'lejos.',
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          onPressed: () => context.push('/perfil/seguridad/denunciar'),
          child: const Text('Hacer una denuncia'),
        ),
      ),
      const SizedBox(height: 40),
      const SectionTitle('Tus denuncias'),
      AsyncSection<SafetyReport>(
        value: ref.watch(ownReportsProvider),
        empty: 'No has enviado denuncias. Aquí verás en qué va cada una.',
        onRetry: () => ref.invalidate(ownReportsProvider),
        builder: (reports) => Panel(
          children: [for (final report in reports) _Report(report: report)],
        ),
      ),
      const SizedBox(height: 40),
      const SectionTitle('Personas bloqueadas'),
      const Text(
        'Ninguna de las dos ve el perfil de la otra. No les avisamos. Para '
        'bloquear a alguien, abre su perfil.',
      ),
      const SizedBox(height: 16),
      AsyncSection<BlockedPerson>(
        value: ref.watch(blockedProvider),
        empty: 'No has bloqueado a nadie.',
        onRetry: () => ref.invalidate(blockedProvider),
        builder: (people) => Panel(
          children: [
            for (final person in people)
              BlockedTile(key: ValueKey(person.accountId), person: person),
          ],
        ),
      ),
    ],
  );
}

class _Report extends StatelessWidget {
  const _Report({required this.report});

  final SafetyReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            '${report.category.label}: ${report.status}',
            style: theme.textTheme.titleMedium,
          ),
          if (report.person case final person?) Text('Sobre $person'),
          Text(report.description),
          if (report.answer case final answer?)
            Text('Respuesta: $answer', style: theme.textTheme.titleMedium),
          Text(
            'Enviada el ${formatDate(toChurchTime(report.sentAt))}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
