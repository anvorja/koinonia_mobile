import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/ask_to_keep.dart';
import '../../../visits/presentation/widgets/address_reader.dart';
import '../../domain/entities/care.dart';
import '../providers/care_providers.dart';
import '../widgets/care_form.dart';
import '../widgets/report_incident.dart';
import '../widgets/visit_facts.dart';

/// For who needs help at home, and for who goes.
class CarePage extends ConsumerWidget {
  const CarePage({super.key});

  static const _title = 'Acompañamiento en casa';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This page stays open in the background: without the account, what it
    // showed goes away.
    if (ref.watch(authControllerProvider).value == null) {
      return const SubPage(
        title: _title,
        children: [Text('Ingresa para pedir acompañamiento.')],
      );
    }
    final assigned = ref.watch(assignedCareProvider);
    final visits = assigned.value ?? const [];
    return SubPage(
      title: _title,
      description:
          'Para quien necesita compañía o ayuda en su casa más de una vez. Tú '
          'decides quién entra y cuándo.',
      onRefresh: () async => ref
        ..invalidate(assignedCareProvider)
        ..invalidate(ownCareProvider),
      children: [
        if (assigned.hasError && !assigned.hasValue && !assigned.isLoading) ...[
          ErrorNotice(
            error: assigned.error!,
            onRetry: () => ref.invalidate(assignedCareProvider),
          ),
          const SizedBox(height: 28),
        ],
        if (visits.isNotEmpty) ...[
          const SectionTitle('Visitas que vas a hacer'),
          Panel(
            children: [
              for (final each in visits)
                _Going(key: ValueKey(each.visit.id), assigned: each),
            ],
          ),
          const SizedBox(height: 16),
          const _Quiet(
            'Queda registro de cada vez que abres una dirección. No la copies '
            'ni la compartas, y no escribas diagnósticos en ninguna parte.',
          ),
          const SizedBox(height: 28),
        ],
        const _Own(),
      ],
    );
  }
}

class _Quiet extends StatelessWidget {
  const _Quiet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _Going extends ConsumerWidget {
  const _Going({super.key, required this.assigned});

  final AssignedCare assigned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AssignedCare(:visit, :responsible) = assigned;
    final accepted = visit.state == CareVisitState.accepted;
    final now = toChurchTime(DateTime.now());
    final started = !visit.day.isAfter(DateTime(now.year, now.month, now.day));
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(assigned.name, style: Theme.of(context).textTheme.titleMedium),
          VisitFacts(visit: visit, title: accepted ? null : 'Ya fueron'),
          Text('Ayuda: ${Help.describe(assigned.help)}'),
          if (responsible != null) Text('Responsable: $responsible'),
          if (accepted && assigned.showsAddress)
            AddressReader(
              read: () => ref.read(careRepositoryProvider).address(visit.id),
            ),
          if (accepted && started)
            ConfirmButton(
              label: 'Ya fuimos',
              message: 'La visita se cierra y dejan de ver la dirección.',
              confirmLabel: 'Sí, ya fuimos',
              onConfirm: () =>
                  changeCare(context, (care) => care.finish(visit.id)),
            ),
          if (accepted)
            ConfirmButton(
              removes: true,
              label: 'No puedo ir',
              message:
                  'La visita se cancela para todos, porque la persona aceptó a '
                  'quienes iban. Avisamos a quien es responsable para que '
                  'proponga otra.',
              confirmLabel: 'Sí, cancelar la visita',
              onConfirm: () =>
                  changeCare(context, (care) => care.cannotGo(visit.id)),
            ),
          ReportIncident(caseId: assigned.caseId, people: assigned.people),
        ],
      ),
    );
  }
}

class _Own extends ConsumerWidget {
  const _Own();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final care = ref.watch(ownCareProvider);
    final own = ref.watch(ownDataProvider);
    final privacy = ref.watch(privacyProvider);
    final (data, choices) = (own.value, privacy.value);
    if (!care.hasValue || data == null || choices == null) {
      final error = care.error ?? own.error ?? privacy.error;
      final loading = care.isLoading || own.isLoading || privacy.isLoading;
      return error != null && !loading
          ? ErrorNotice(
              error: error,
              onRetry: () => ref
                ..invalidate(ownCareProvider)
                ..invalidate(ownDataProvider)
                ..invalidate(privacyProvider),
            )
          : const LoadingNotice();
    }
    if (care.value case final asked?) {
      return _Asked(key: ValueKey(asked.id), care: asked);
    }
    final address = data.personal?.address ?? data.official?.address;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Pedir que te acompañen'),
        const Text(
          'Una persona responsable de la iglesia revisa tu caso y te propone '
          'una visita. Antes de aceptar ves quiénes van. La primera vez '
          'siempre van dos personas o más.',
        ),
        const SizedBox(height: 16),
        if (!choices.isGiven(Purpose.personalData))
          AskToKeep(
            why: 'Para guardar tu solicitud, primero danos permiso.',
            privacy: choices,
          )
        else if (address == null) ...[
          const Text(
            'Falta tu dirección. Escríbela en «Tus datos» y vuelve aquí. Nadie '
            'la ve hasta que aceptes una visita.',
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.push('/perfil/datos'),
            child: const Text('Escribir mi dirección'),
          ),
        ] else
          const CareForm(),
        const SizedBox(height: 16),
        const _Quiet('En una emergencia, llama primero al 123.'),
      ],
    );
  }
}

class _Asked extends StatefulWidget {
  const _Asked({super.key, required this.care});

  final OwnCare care;

  @override
  State<_Asked> createState() => _AskedState();
}

class _AskedState extends State<_Asked> {
  bool _changing = false;

  @override
  Widget build(BuildContext context) {
    final OwnCare(:id, :help, :waiting, :responsible, :visit, :people) =
        widget.care;
    return Panel(
      children: [
        Padding(
          padding: AppTheme.blockPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                waiting
                    ? 'Ya recibimos tu solicitud'
                    : 'Tu caso lo lleva '
                          '${responsible ?? 'una persona del equipo'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (waiting)
                const Text('Te avisamos cuando alguien se haga responsable.')
              else if (visit == null)
                const Text('Cuando te propongan una visita, la verás aquí.'),
              if (_changing)
                CareForm(
                  help: help,
                  onClose: () => setState(() => _changing = false),
                )
              else ...[
                Text('Pediste: ${Help.describe(help)}'),
                OutlinedButton(
                  onPressed: () => setState(() => _changing = true),
                  child: const Text('Cambiar lo que pedí'),
                ),
                ConfirmButton(
                  removes: true,
                  label: 'Ya no lo necesito',
                  message:
                      'Cerramos tu caso. Si hay una visita pendiente, se '
                      'cancela. Puedes volver a pedirlo cuando quieras.',
                  confirmLabel: 'Sí, cerrarlo',
                  onConfirm: () =>
                      changeCare(context, (care) => care.withdraw()),
                ),
                ReportIncident(caseId: id, people: people),
              ],
            ],
          ),
        ),
        if (visit != null) _Proposal(key: ValueKey(visit.id), visit: visit),
      ],
    );
  }
}

class _Proposal extends StatelessWidget {
  const _Proposal({super.key, required this.visit});

  final CareVisit visit;

  @override
  Widget build(BuildContext context) {
    final accepted = visit.state == CareVisitState.accepted;
    Future<void> answer(bool yes) =>
        changeCare(context, (care) => care.answer(visit.id, accepted: yes));
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            accepted ? 'Tu próxima visita' : 'Te proponen una visita',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          VisitFacts(visit: visit),
          Text(
            accepted
                ? 'Ya pueden ver tu dirección, hasta que termine la visita.'
                : 'Si aceptas, solo quienes van verán tu dirección, hasta que '
                      'termine la visita.',
          ),
          if (accepted)
            ConfirmButton(
              removes: true,
              label: 'Cancelar esta visita',
              message:
                  'Avisamos a quienes iban y dejan de ver tu dirección. Tu '
                  'caso sigue abierto.',
              confirmLabel: 'Sí, cancelarla',
              onConfirm: () => answer(false),
            )
          else ...[
            ActionButton(
              label: 'Aceptar la visita',
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.go,
                foregroundColor: AppTheme.onGo,
              ),
              onPressed: () => answer(true),
            ),
            ConfirmButton(
              label: 'No, gracias',
              message:
                  'Avisamos a quien lleva tu caso. Puede proponerte otra '
                  'visita.',
              confirmLabel: 'Sí, rechazarla',
              onConfirm: () => answer(false),
            ),
          ],
        ],
      ),
    );
  }
}
