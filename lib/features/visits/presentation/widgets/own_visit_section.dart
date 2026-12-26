import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/visit.dart';
import '../providers/visits_providers.dart';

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
            null => const _Ask(),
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
        label: 'Ya no la necesito',
        message: 'Cancelaremos la visita. Puedes pedir otra cuando quieras.',
        confirmLabel: 'Sí, cancelar',
        onConfirm: () => changeVisits(context, (visits) => visits.withdraw()),
      ),
    ],
  );
}

class _Ask extends StatefulWidget {
  const _Ask();

  @override
  State<_Ask> createState() => _AskState();
}

class _AskState extends State<_Ask> with Attempt {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        const Text(
          'Si estás pasando por una enfermedad, una pérdida o un momento '
          'difícil, alguien puede ir a verte. No hace falta que escribas el '
          'motivo.',
        ),
        const Text(
          'Usamos la dirección que está en «Tus datos». La ven la oficina y '
          'quien vaya a tu casa.',
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: busy
                  ? null
                  : () => attempt(
                      () => changeVisits(context, (visits) => visits.ask()),
                    ),
              child: Text(busy ? 'Enviando…' : 'Quiero que me visiten'),
            ),
            OutlinedButton(
              onPressed: () => context.push('/perfil/datos'),
              child: const Text('Tus datos'),
            ),
          ],
        ),
        if (error case final error?) FormError(error),
        Text(
          'En una emergencia, llama primero al 123.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
