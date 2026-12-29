import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../volunteers/domain/entities/volunteering.dart';
import '../../domain/entities/office_clearance.dart';
import '../../domain/entities/office_work.dart';
import '../providers/office_providers.dart';
import '../widgets/clear_form.dart';
import '../widgets/office_gate.dart';

class OfficeClearancesPage extends StatelessWidget {
  const OfficeClearancesPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.clearances.label,
    allowed: OfficeWork.clearances.isFor,
    builder: (_) => const _Clearances(),
  );
}

class _Clearances extends ConsumerWidget {
  const _Clearances();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(clearancesProvider);
    void again() => ref.invalidate(clearancesProvider);
    return SubPage(
      title: OfficeWork.clearances.label,
      description:
          'Quién puede servir con niños, con personas vulnerables, con dinero o '
          'llevar personas en carro. Ser miembro o estar bautizado no basta: habla antes con la persona.',
      onRefresh: () async => again(),
      children: [
        const SectionTitle('Esperan tu autorización'),
        AsyncSection<WaitingClearance>(
          value: value.whenData((desk) => desk.waiting),
          empty: 'Nadie espera una autorización.',
          onRetry: again,
          builder: (waiting) => Panel(
            children: [
              for (final each in waiting)
                _Waiting(
                  key: ValueKey((each.code, each.risk, each.service)),
                  waiting: each,
                ),
            ],
          ),
        ),
        if (value.value case final desk?) ...[
          const SizedBox(height: 28),
          const SectionTitle('Personas autorizadas'),
          if (desk.cleared.isEmpty)
            const Text('Todavía no hay personas autorizadas.')
          else
            Panel(
              children: [
                for (final each in desk.cleared)
                  _Cleared(
                    key: ValueKey((each.accountId, each.risk, each.until)),
                    clearance: each,
                  ),
              ],
            ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: ClearForm(label: 'Autorizar a otra persona'),
          ),
        ],
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({super.key, required this.waiting});

  final WaitingClearance waiting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(waiting.name, style: theme.textTheme.titleMedium),
          Text(waiting.risk.label, style: theme.textTheme.labelLarge),
          Text(
            'Código ${waiting.code}. Se ofreció para ${waiting.service}, de '
            '${waiting.ministry}',
          ),
          if (waiting.own)
            const Text('A ti te debe autorizar otro pastor.')
          else
            ClearForm(
              label: 'Autorizar',
              code: waiting.code,
              risk: waiting.risk,
            ),
        ],
      ),
    );
  }
}

class _Cleared extends StatelessWidget {
  const _Cleared({super.key, required this.clearance});

  final Clearance clearance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = formatDate(clearance.until);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(clearance.name, style: theme.textTheme.titleMedium),
          Text(
            '${clearance.risk.label}. '
            '${clearance.current ? 'Hasta el' : 'Venció el'} $day',
            style: theme.textTheme.labelLarge,
          ),
          Text(clearance.basis),
          Text(
            'Código ${clearance.code}'
            '${clearance.by == null ? '' : '. Autorizó ${clearance.by}'}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          ClearForm(
            label: 'Renovar',
            code: clearance.code,
            risk: clearance.risk,
            basis: clearance.basis,
          ),
          ConfirmButton(
            removes: true,
            label: 'Quitar la autorización',
            message: clearance.risk == Risk.driving
                ? 'Los viajes que ${clearance.name} publicó se cancelan en '
                      'unos minutos y avisamos a los pasajeros.'
                : '${clearance.name} deja de servir ahora mismo en las tareas '
                      'de este tipo, y le avisamos.',
            confirmLabel: 'Sí, quitarla',
            onConfirm: () => changeOffice(
              context,
              (office) => office.revokeClearance(clearance),
            ),
          ),
        ],
      ),
    );
  }
}
