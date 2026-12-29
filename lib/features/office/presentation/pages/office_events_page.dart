import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_event.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';

class OfficeEventsPage extends StatelessWidget {
  const OfficeEventsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Editar la agenda',
    allowed: (account) => account.editsAgenda,
    builder: (_) => const _Events(),
  );
}

class _Events extends ConsumerWidget {
  const _Events();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: 'Editar la agenda',
    description:
        'Abre un encuentro para corregirlo o cancelarlo. Los nuevos, y quién '
        'vino, se registran en la web.',
    onRefresh: () async => ref.invalidate(officeEventsProvider),
    children: [
      AsyncSection<OfficeEvent>(
        value: ref.watch(officeEventsProvider),
        only: (event) => !event.ended,
        empty: 'No hay encuentros próximos.',
        onRetry: () => ref.invalidate(officeEventsProvider),
        builder: (events) => Panel(
          children: [
            for (final event in events)
              LinkRow(
                icon: event.status == EventStatus.cancelled
                    ? Icons.event_busy_outlined
                    : Icons.event_outlined,
                title: event.details.title,
                text:
                    '${event.status.label}. '
                    '${formatDay(event.details.starts)}, '
                    '${formatTime(event.details.starts)}',
                onTap: () =>
                    context.go('/perfil/administracion/agenda/${event.id}'),
              ),
          ],
        ),
      ),
    ],
  );
}
