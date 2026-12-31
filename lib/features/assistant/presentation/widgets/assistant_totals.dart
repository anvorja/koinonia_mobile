import 'package:flutter/material.dart';

import '../../../../core/widgets/page_body.dart';

/// How some questions ended. Nobody can be told apart here.
class AssistantTotals extends StatelessWidget {
  const AssistantTotals(this.totals, {super.key});

  final Map<String, int> totals;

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

  int _count(List<String> kinds) =>
      kinds.fold(0, (all, kind) => all + (totals[kind] ?? 0));

  String get _average {
    final asked = _count(['COMPANY']);
    if (asked == 0) return 'Sin datos';
    final seconds = _count(['COMPANY_TIME']) / asked / 1000;
    return '${seconds.toStringAsFixed(1).replaceFirst('.', ',')} s';
  }

  @override
  Widget build(BuildContext context) => Panel(
    children: [
      for (final MapEntry(key: name, value: kinds) in _rows.entries)
        _Row(name, '${_count(kinds)}'),
      _Row('Tiempo promedio de la IA', _average),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(this.name, this.value);

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 16,
        children: [
          Expanded(child: Text(name)),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    ),
  );
}
