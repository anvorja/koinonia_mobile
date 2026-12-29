import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../../domain/entities/assistant_control.dart';

/// Cents are not enough: one question costs less than one.
String _money(double dollars) =>
    'US\$ ${dollars.toStringAsFixed(4).replaceFirst('.', ',')}';

class AssistantSpend extends StatelessWidget {
  const AssistantSpend(this.control, {super.key});

  final AssistantControl control;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = (control.spent / control.dollars).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(_money(control.spent), style: theme.textTheme.headlineSmall),
        LinearProgressIndicator(
          value: share,
          semanticsLabel: 'Parte del tope que se ha gastado',
        ),
        Text(
          '${(share * 100).round()} % del tope de ${control.dollars} dólares. '
          'Al llegar, deja de responder hasta el mes siguiente.',
        ),
        if (control.days.isEmpty)
          const Text('Todavía nadie ha preguntado.')
        else
          Panel(
            children: [
              for (final each in control.days)
                SharingBlock(
                  title: formatDate(each.day),
                  facts: [
                    control.titleOf(each.model),
                    '${each.questions} preguntas, ${each.useless} sin '
                        'respuesta. Costo: ${_money(each.cost)}',
                  ],
                ),
            ],
          ),
        Text(
          'Lo calculamos con lo que informa cada empresa y sus precios '
          'publicados. La factura de la empresa es la que vale. Aquí no se ve '
          'quién preguntó ni qué.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
