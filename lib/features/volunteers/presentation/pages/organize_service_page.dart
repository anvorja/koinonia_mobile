import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../domain/entities/volunteering.dart';
import '../providers/volunteers_providers.dart';
import '../volunteer_labels.dart';
import '../widgets/service_facts.dart';
import '../widgets/service_form.dart';

class OrganizeServicePage extends ConsumerStatefulWidget {
  const OrganizeServicePage({super.key});

  @override
  ConsumerState<OrganizeServicePage> createState() =>
      _OrganizeServicePageState();
}

class _OrganizeServicePageState extends ConsumerState<OrganizeServicePage> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(serviceDeskProvider);
    final ministries = value.value?.ministries;
    return SubPage(
      title: 'Pedir voluntarios',
      description:
          'Di qué hace falta en tu ministerio y acepta a quienes se ofrecen.',
      onRefresh: () async => ref.invalidate(serviceDeskProvider),
      children: [
        if (ministries != null)
          if (ministries.isEmpty)
            const Text(
              'Todavía no hay ministerios. Se crean en la web, en «Grupos, '
              'ministerios y sectores».',
            )
          else if (_writing)
            ServiceForm(
              ministries: ministries,
              onClose: () => setState(() => _writing = false),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.go,
                  foregroundColor: AppTheme.onGo,
                ),
                onPressed: () => setState(() => _writing = true),
                child: const Text('Pedir voluntarios'),
              ),
            ),
        const SizedBox(height: 24),
        AsyncSection<OrganizedService>(
          value: value.whenData((desk) => desk.services),
          empty: 'Todavía no has pedido voluntarios.',
          onRetry: () => ref.invalidate(serviceDeskProvider),
          builder: (services) => Panel(
            children: [
              for (final open in [true, false])
                for (final service in services)
                  if (service.open == open)
                    _Organized(
                      key: ValueKey('${service.id}-${service.version}'),
                      service: service,
                    ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Organized extends StatefulWidget {
  const _Organized({super.key, required this.service});

  final OrganizedService service;

  @override
  State<_Organized> createState() => _OrganizedState();
}

class _OrganizedState extends State<_Organized> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = widget.service;
    final about = service.about;
    if (_editing) {
      return Padding(
        padding: AppTheme.blockPadding,
        child: ServiceForm(
          service: service,
          onClose: () => setState(() => _editing = false),
        ),
      );
    }
    void openPeople() => context.go('/inicio/voluntariado/pedir/${service.id}');
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(about.title, style: theme.textTheme.titleMedium),
          Text(
            '${service.ministry}. ${describeService(service)}',
            style: theme.textTheme.labelLarge,
          ),
          ServiceFacts(about: about, risk: service.risk),
          if (service.waiting > 0)
            Text(
              service.waiting == 1
                  ? '1 persona espera tu respuesta'
                  : '${service.waiting} personas esperan tu respuesta',
              style: theme.textTheme.labelLarge,
            ),
          Text(
            '${about.chat == null ? '' : 'Con grupo de WhatsApp. '}Recibe '
            'personas hasta el ${formatDate(about.until)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              if (service.state != ServiceState.cancelled)
                if (service.waiting > 0)
                  FilledButton(
                    onPressed: openPeople,
                    child: const Text('Personas'),
                  )
                else
                  OutlinedButton(
                    onPressed: openPeople,
                    child: const Text('Personas'),
                  ),
              if (service.open) ...[
                OutlinedButton(
                  onPressed: () => setState(() => _editing = true),
                  child: const Text('Cambiar'),
                ),
                ConfirmButton(
                  removes: true,
                  label: 'Cerrar',
                  message:
                      'Nadie más se podrá ofrecer. A quienes esperan respuesta '
                      'les avisamos que ya terminó.',
                  confirmLabel: 'Sí, cerrar',
                  onConfirm: () => changeVolunteers(
                    context,
                    (volunteers) => volunteers.close(service),
                  ),
                ),
                TextAction(
                  label: 'Cancelar el servicio',
                  removes: true,
                  field: '¿Por qué se cancela?',
                  help:
                      'Lo leerán quienes sirven allí y quienes se ofrecieron.',
                  maxLength: 200,
                  send: 'Sí, cancelar',
                  onSend: (reason) => changeVolunteers(
                    context,
                    (volunteers) => volunteers.cancel(service, reason),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
