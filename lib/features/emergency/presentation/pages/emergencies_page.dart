import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/second_factor_notice.dart';
import '../../../auth/presentation/widgets/watch_notice.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/ask_to_keep.dart';
import '../../domain/entities/emergency.dart';
import '../providers/emergency_providers.dart';
import '../widgets/bulletins.dart';
import '../widgets/open_form.dart';
import '../widgets/own_answer.dart';
import '../widgets/own_offer.dart';
import '../widgets/task_tile.dart';

class EmergenciesPage extends ConsumerWidget {
  const EmergenciesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(emergenciesProvider);
    final current = reading.value;
    final watching = ref.watch(watchingProvider);
    final tasks = watching
        ? const AsyncValue<List<EmergencyTask>>.data([])
        : ref.watch(emergencyTasksProvider);
    final theme = Theme.of(context);
    return SubPage(
      title: 'Emergencias',
      description:
          'Para que la iglesia se organice y ayude cuando pasa algo grave.',
      onRefresh: () async => ref
        ..invalidate(emergenciesProvider)
        ..invalidate(emergencyTasksProvider)
        ..invalidate(ledEmergenciesProvider),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: AppTheme.panelShape,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                'Si alguien está en peligro, llama al 123',
                style: theme.textTheme.titleMedium,
              ),
              const Text('Koinonía no reemplaza a las autoridades.'),
              const OutsideButton(
                label: 'Llamar al 123',
                link: 'tel:123',
                failure: 'No pudimos abrir el teléfono. Marca 123.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const WatchNotice(),
        if (tasks.hasError && !tasks.hasValue && !tasks.isLoading) ...[
          ErrorNotice(
            error: tasks.error!,
            onRetry: () => ref.invalidate(emergencyTasksProvider),
          ),
          const SizedBox(height: 28),
        ],
        if (tasks.value case final own? when own.isNotEmpty) ...[
          const SectionTitle('Te piden ir a ayudar'),
          Panel(
            children: [
              for (final each in own)
                // Opened again when it changes: the place is not kept.
                TaskTile(key: ValueKey((each.id, each.going)), task: each),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Queda registro de cada vez que abres un lugar. No lo copies ni lo '
            'compartas.',
          ),
          const SizedBox(height: 28),
        ],
        AsyncSection(
          value: reading.whenData((current) => current.open),
          empty:
              'No hay ninguna emergencia activa. Si la iglesia activa una, te '
              'avisamos.',
          onRetry: () => ref.invalidate(emergenciesProvider),
          builder: (open) => Column(
            spacing: 20,
            children: [
              for (final each in open)
                _Current(
                  key: ValueKey(each.id),
                  emergency: each,
                  current: watching ? null : current,
                ),
            ],
          ),
        ),
        if (!watching && (current?.mayOpen ?? false)) ...[
          const SizedBox(height: 28),
          const _Leading(),
        ],
      ],
    );
  }
}

class _Current extends StatelessWidget {
  const _Current({super.key, required this.emergency, required this.current});

  final OpenEmergency emergency;

  /// Null for who only looks.
  final CurrentEmergencies? current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Panel(
      children: [
        Padding(
          padding: AppTheme.blockPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(emergency.title, style: theme.textTheme.titleLarge),
              Text('Zona: ${emergency.zone}'),
              if (emergency.closedZones case final zones?)
                Text(
                  'Zonas cerradas, no entres: $zones',
                  style: theme.textTheme.labelLarge,
                ),
              const SizedBox(height: 4),
              Bulletins(emergency.bulletins),
            ],
          ),
        ),
        if (current case final current?)
          Padding(
            padding: AppTheme.blockPadding,
            child: _Ready(
              current: current,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  OwnAnswerBlock(emergency: emergency),
                  OwnOfferBlock(emergency: emergency),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// What is missing before answering is said here, with the way to complete it.
class _Ready extends ConsumerWidget {
  const _Ready({required this.current, required this.child});

  final CurrentEmergencies current;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (current.needsAdult) {
      return const Text(
        'Un adulto responde por los menores de edad que lo acompañan. Si eres '
        'adulto, escribe tu fecha de nacimiento en «Tus datos».',
      );
    }
    if (!current.needsConsent) return child;
    final privacy = ref.watch(privacyProvider);
    return switch (privacy.value) {
      final choices? when choices.isGiven(Purpose.personalData) => child,
      final choices? => AskToKeep(
        why: 'Para guardar tu respuesta, primero danos permiso.',
        privacy: choices,
      ),
      null when privacy.hasError && !privacy.isLoading => ErrorNotice(
        error: privacy.error!,
        onRetry: () => ref.invalidate(privacyProvider),
      ),
      null => const LoadingNotice(),
    };
  }
}

/// For the pastors and those they trust.
class _Leading extends ConsumerStatefulWidget {
  const _Leading();

  @override
  ConsumerState<_Leading> createState() => _LeadingState();
}

class _LeadingState extends ConsumerState<_Leading> {
  bool _opening = false;

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(authControllerProvider).value;
    if (account?.secondFactorNeeded ?? false) return const SecondFactorNotice();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Dirigir'),
        AsyncSection(
          value: ref.watch(ledEmergenciesProvider),
          empty: 'No estás dirigiendo ninguna emergencia.',
          onRetry: () => ref.invalidate(ledEmergenciesProvider),
          builder: (led) =>
              Panel(children: [for (final each in led) _Led(each)]),
        ),
        const SizedBox(height: 16),
        if (_opening)
          OpenForm(onClose: () => setState(() => _opening = false))
        else
          OutlinedButton(
            onPressed: () => setState(() => _opening = true),
            child: const Text('Activar una emergencia'),
          ),
      ],
    );
  }
}

class _Led extends StatelessWidget {
  const _Led(this.emergency);

  final LedEmergency emergency;

  @override
  Widget build(BuildContext context) {
    final LedEmergency(:id, :title, :openedAt, :closedAt, :summary) = emergency;
    final from = formatDate(toChurchTime(openedAt));
    return ListTile(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        [
          if (closedAt == null)
            'Activa desde el $from'
          else
            'Del $from al ${formatDate(toChurchTime(closedAt))}',
          if (summary != null)
            'Respuestas «Estoy bien»: ${summary.safe}. Pidieron ayuda: '
                '${summary.asked}. Recibieron ayuda: ${summary.helped}. En '
                'total, ${countPeople(summary.people)}. Ofrecieron ayuda: '
                '${summary.offers}.',
        ].join('\n'),
      ),
      trailing: closedAt == null ? const Icon(Icons.chevron_right) : null,
      onTap: closedAt == null
          ? () => context.go('/inicio/emergencias/$id')
          : null,
    );
  }
}
