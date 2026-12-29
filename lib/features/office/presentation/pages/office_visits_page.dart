import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../visits/presentation/widgets/address_reader.dart';
import '../../domain/entities/office_visit.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/office_gate.dart';
import '../widgets/text_action.dart';

class OfficeVisitsPage extends StatelessWidget {
  const OfficeVisitsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.visits.label,
    allowed: OfficeWork.visits.isFor,
    builder: (_) => const _Open(),
  );
}

class _Open extends ConsumerWidget {
  const _Open();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: OfficeWork.visits.label,
    description:
        'Personas que quieren que la iglesia las visite. Queda registro de '
        'quién abre cada dirección.',
    onRefresh: () async => ref.invalidate(officeVisitsProvider),
    children: [
      AsyncSection<OfficeVisit>(
        value: ref.watch(officeVisitsProvider),
        empty:
            'Nadie espera una visita. Para abrir una, busca a la persona en '
            '«Fichas», en la web.',
        onRetry: () => ref.invalidate(officeVisitsProvider),
        builder: (visits) => Panel(
          children: [
            for (final visit in visits)
              _Visit(
                key: ValueKey('${visit.id}-${visit.version}'),
                visit: visit,
              ),
          ],
        ),
      ),
    ],
  );
}

class _Visit extends ConsumerWidget {
  const _Visit({super.key, required this.visit});

  final OfficeVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(visit.name, style: theme.textTheme.titleMedium),
              Text(
                visit.assigned
                    ? 'Va ${visit.visitor ?? 'alguien sin nombre'}'
                    : 'Falta elegir quién va',
              ),
              Text(
                'Pedida el ${formatDate(toChurchTime(visit.askedAt))}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          AddressReader(
            read: () =>
                ref.read(officeRepositoryProvider).visitAddress(visit.id),
          ),
          TextAction(
            label: visit.assigned ? 'Enviar a otra persona' : 'Elegir quién va',
            field: 'Código de quien va',
            help:
                'Está en su perfil. Debe tener un rol de pastor, secretaría, '
                'protección o líder.',
            code: true,
            maxLength: 20,
            send: 'Asignar la visita',
            onSend: (code) => changeOffice(
              context,
              (office) => office.chooseVisitor(visit, code),
            ),
          ),
          if (visit.assigned)
            ConfirmButton(
              label: 'Ya se hizo',
              message:
                  'La visita se cierra y quien fue deja de ver la dirección.',
              confirmLabel: 'Sí, ya se hizo',
              onConfirm: () => changeOffice(
                context,
                (office) => office.closeVisit(visit, done: true),
              ),
            ),
          ConfirmButton(
            removes: true,
            label: 'Cancelar visita',
            message: 'La persona podrá pedir otra.',
            confirmLabel: 'Sí, cancelar',
            onConfirm: () => changeOffice(
              context,
              (office) => office.closeVisit(visit, done: false),
            ),
          ),
        ],
      ),
    );
  }
}
