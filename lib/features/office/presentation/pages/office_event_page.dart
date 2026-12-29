import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/office_event.dart';
import '../../domain/repositories/office_repository.dart';
import '../providers/office_providers.dart';
import '../widgets/action_button.dart';
import '../widgets/event_form.dart';
import '../widgets/office_gate.dart';

class OfficeEventPage extends StatelessWidget {
  const OfficeEventPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Encuentro',
    allowed: (account) => account.editsAgenda,
    builder: (_) => _Event(id: id),
  );
}

class _Event extends ConsumerWidget {
  const _Event({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: 'Encuentro',
    children: [
      AsyncSection<OfficeEvent>(
        value: ref.watch(officeEventsProvider),
        only: (event) => event.id == id && !event.ended,
        empty: 'No encontramos ese encuentro, o ya terminó.',
        onRetry: () => ref.invalidate(officeEventsProvider),
        builder: (found) => _Details(
          key: ValueKey('$id-${found.first.version}'),
          event: found.first,
        ),
      ),
    ],
  );
}

class _Details extends StatelessWidget {
  const _Details({super.key, required this.event});

  final OfficeEvent event;

  /// Back to the list, where the new state is seen.
  Future<void> _change(
    BuildContext context,
    Future<void> Function(OfficeRepository office) change,
  ) async {
    final router = GoRouter.of(context);
    await changeOffice(context, change);
    router.go('/perfil/administracion/agenda');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final OfficeEvent(:details, :status) = event;
    final capacity = details.capacity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(details.title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          '${status.label}. ${formatDay(details.starts)}, '
          '${formatTime(details.starts)}',
        ),
        if (details.signUp || event.signedUp > 0)
          Text(
            [
              event.signedUp == 1
                  ? '1 inscrito'
                  : '${event.signedUp} inscritos',
              if (capacity != null) 'de $capacity cupos',
            ].join(' '),
          ),
        const SizedBox(height: 24),
        if (status == EventStatus.cancelled)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'La agenda avisa que está cancelado. Si al final sí se hace, '
              'publícalo de nuevo.',
            ),
          )
        else ...[
          EventForm(
            details: details,
            onSave: (changed) =>
                _change(context, (office) => office.saveEvent(event, changed)),
          ),
          const SizedBox(height: 32),
        ],
        if (status == EventStatus.published)
          ConfirmButton(
            removes: true,
            label: 'Cancelar el encuentro',
            message:
                'Seguirá en la agenda con el aviso «Cancelado», y lo sabrán '
                'quienes se inscribieron. Puedes publicarlo de nuevo.',
            confirmLabel: 'Sí, cancelarlo',
            onConfirm: () =>
                _change(context, (office) => office.cancelEvent(event)),
          )
        else ...[
          if (status == EventStatus.draft)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('Si cambiaste algo, guárdalo antes de publicar.'),
            ),
          ActionButton(
            label: status == EventStatus.draft
                ? 'Publicar'
                : 'Publicar de nuevo',
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.go,
              foregroundColor: AppTheme.onGo,
            ),
            onPressed: () =>
                _change(context, (office) => office.publishEvent(event)),
          ),
        ],
      ],
    );
  }
}
