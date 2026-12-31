import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../domain/entities/assistant_control.dart';
import '../providers/assistant_providers.dart';
import 'assistant_totals.dart';

/// How the questions of the church ended. The trials are counted apart.
class AssistantGuard extends StatelessWidget {
  const AssistantGuard(this.control, {super.key});

  static const _shown = Duration(days: 30);

  final AssistantControl control;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final since = control.countedSince;
    final recent = since != null && DateTime.now().difference(since) < _shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          recent
              ? 'Preguntas desde el ${formatDate(toChurchTime(since))}, '
                    '${formatTime(toChurchTime(since))}: '
                    '${control.count(['ASKED'])}'
              : 'Preguntas en los últimos 30 días: '
                    '${control.count(['ASKED'])}',
        ),
        const Text('Se actualiza sola cada 30 segundos.'),
        AssistantTotals(control.totals),
        Text(
          'Son solo cantidades. No se guarda qué escribió cada persona. Lo que '
          'preguntas en modo de prueba se cuenta en «Pruebas».',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        ConfirmButton(
          label: 'Poner en ceros',
          message:
              'Estas cantidades vuelven a contar desde ahora y no podrás ver '
              'las de antes. No cambian el gasto, el tope, los límites ni las '
              'pausas.',
          confirmLabel: 'Sí, poner en ceros',
          onConfirm: () => changeAssistant(
            context,
            (assistant) => assistant.restartTotals(),
          ),
        ),
      ],
    );
  }
}
