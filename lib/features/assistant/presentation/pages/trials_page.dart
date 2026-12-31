import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/trial.dart';
import '../providers/assistant_providers.dart';
import '../widgets/dollars.dart';

String trialName(Trial trial) {
  final at = toChurchTime(trial.startedAt);
  return '${formatDate(at)}, ${formatTime(at)}';
}

/// What the super administrator asked in test mode, each time apart.
class TrialsPage extends StatelessWidget {
  const TrialsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Pruebas del asistente',
    allowed: (account) => account.technical,
    builder: (_) => const _Trials(),
  );
}

class _Trials extends ConsumerWidget {
  const _Trials();

  static String _about(Trial trial) => [
    trial.asked == 1 ? '1 pregunta' : '${trial.asked} preguntas',
    inDollars(trial.cost),
    if (trial.wrong > 0) '${trial.wrong} por corregir',
  ].join(', ');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trials = ref.watch(trialsProvider);
    void again() => ref.invalidate(trialsProvider);
    return SubPage(
      title: 'Pruebas del asistente',
      description:
          'Lo que preguntaste en modo de prueba. Cada día queda aparte, con '
          'sus propias cantidades.',
      onRefresh: () async => again(),
      children: [
        if (trials.value?.any((each) => each.open) ?? false) ...[
          ConfirmButton(
            label: 'Empezar otra prueba',
            message:
                'Tu próxima pregunta abrirá una prueba nueva, sin esperar a '
                'mañana.',
            confirmLabel: 'Empezar otra',
            onConfirm: () => changeAssistant(
              context,
              (assistant) => assistant.finishTrial(),
            ),
          ),
          const SizedBox(height: 20),
        ],
        AsyncSection(
          value: trials,
          empty:
              'Todavía no hay pruebas. Enciende «Modo de prueba» y pregunta en '
              '«Asistente».',
          onRetry: again,
          builder: (items) => Panel(
            children: [
              for (final each in items)
                LinkRow(
                  icon: Icons.forum_outlined,
                  title: trialName(each),
                  text: _about(each),
                  onTap: () => context.push(
                    '/perfil/administracion/asistente/pruebas/${each.id}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
