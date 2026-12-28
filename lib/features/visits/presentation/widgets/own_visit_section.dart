import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/visit.dart';
import '../providers/visits_providers.dart';
import 'ask_visit.dart';

/// Asking the church to come, or how that request is going.
class OwnVisitSection extends ConsumerWidget {
  const OwnVisitSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(ownVisitProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Que la iglesia te visite'),
        // Null is an answer: there is no visit.
        if (value.hasValue)
          switch (value.value) {
            final visit? => _Open(visit: visit),
            null => const AskVisit(),
          }
        else if (value.hasError && !value.isLoading)
          ErrorNotice(
            error: value.error!,
            onRetry: () => ref.invalidate(ownVisitProvider),
          )
        else
          const LoadingNotice(),
      ],
    );
  }
}

class _Open extends StatelessWidget {
  const _Open({required this.visit});

  final OwnVisit visit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Text(
        visit.assigned
            ? 'Te va a visitar ${visit.visitor ?? 'una persona de la iglesia'}. '
                  'Ve tu dirección hasta que termine la visita.'
            : 'Recibimos tu solicitud. Aquí verás quién te va a visitar.',
        style: Theme.of(context).textTheme.labelLarge,
      ),
      ConfirmButton(
        removes: true,
        label: 'Ya no la necesito',
        message: 'Cancelaremos la visita. Puedes pedir otra cuando quieras.',
        confirmLabel: 'Sí, cancelar',
        onConfirm: () => changeVisits(context, (visits) => visits.withdraw()),
      ),
    ],
  );
}
