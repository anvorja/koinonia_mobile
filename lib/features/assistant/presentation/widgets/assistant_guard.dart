import 'package:flutter/material.dart';

import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/assistant_control.dart';

/// How the questions of the last 30 days ended. Nobody can be told apart here.
class AssistantGuard extends StatelessWidget {
  const AssistantGuard(this.control, {super.key});

  final AssistantControl control;

  static const _rows = {
    'Respondidas sin usar la IA': ['KNOWN'],
    'Repetidas, sin volver a pagar': ['REMEMBERED'],
    'Enviadas a la IA': ['COMPANY'],
    'Saludos y conversación, sin usar la IA': ['SMALL_TALK'],
    'Rechazadas antes de la IA': [
      'OUT_OF_SCOPE',
      'MIXED_INTENT',
      'SENSITIVE_INFORMATION',
      'PROMPT_INJECTION',
      'PROFANITY',
      'SEXUAL_CONTENT',
    ],
    'Intentos de manipularlo': ['PROMPT_INJECTION'],
    'Groserías y ofensas': ['PROFANITY'],
    'Contenido sexual': ['SEXUAL_CONTENT'],
    'Preguntas por datos de personas': ['SENSITIVE_INFORMATION'],
    'Enviadas a hablar con un pastor': ['ADVICE'],
    'No se entendieron': ['AMBIGUOUS'],
    'Frenadas por ser muchas seguidas': ['LIMITED'],
    'Pausas': ['PAUSED'],
    'Intentos durante una pausa': ['BLOCKED'],
    'Fallos de la empresa': ['COMPANY_FAILED'],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text('Preguntas en los últimos 30 días: ${control.count(['ASKED'])}'),
        const Text('Se actualiza sola cada 30 segundos.'),
        Panel(
          children: [
            for (final MapEntry(key: name, value: kinds) in _rows.entries)
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    spacing: 16,
                    children: [
                      Expanded(child: Text(name)),
                      Text(
                        '${control.count(kinds)}',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        Text(
          'Son solo cantidades. No se guarda qué escribió cada persona.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
