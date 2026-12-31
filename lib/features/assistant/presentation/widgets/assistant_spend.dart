import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../../domain/entities/assistant_control.dart';
import '../providers/assistant_providers.dart';
import 'day_bars.dart';
import 'dollars.dart';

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
        Text(inDollars(control.spent), style: theme.textTheme.headlineSmall),
        LinearProgressIndicator(
          value: share,
          semanticsLabel: 'Parte del tope que se ha gastado',
        ),
        Text(
          '${(share * 100).round()} % del tope de ${control.dollars} dólares. '
          'Hoy van ${inDollars(control.today)}.',
        ),
        Text(switch (control.level) {
          BudgetLevel.normal =>
            'Al llegar al tope, la IA deja de usarse hasta el mes siguiente. '
                'Las respuestas que no la necesitan siguen.',
          BudgetLevel.alert =>
            'Atención: ya se gastó más del 70 % del mes. Desde el 85 % cada '
                'pregunta gasta menos.',
          BudgetLevel.economy =>
            'Modo de ahorro: ya se gastó más del 85 % del mes y cada pregunta '
                'gasta menos.',
          BudgetLevel.closed =>
            'Se llegó al tope. Este mes solo se responde lo que no necesita la '
                'IA.',
        }),
        Panel(
          children: [
            for (final each in control.options) _ModelMonth(control, each),
          ],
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
                        'respuesta. Costo: ${inDollars(each.cost)}',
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

/// What one model used this month, and what is left in its company.
class _ModelMonth extends ConsumerStatefulWidget {
  const _ModelMonth(this.control, this.option);

  final AssistantControl control;
  final ModelOption option;

  @override
  ConsumerState<_ModelMonth> createState() => _ModelMonthState();
}

class _ModelMonthState extends ConsumerState<_ModelMonth> with Attempt {
  String? _balance;

  Future<void> _see() => attempt(() async {
    final option = widget.option;
    final said = await ref
        .read(assistantRepositoryProvider)
        .balance(option.model);
    _balance = said == null
        ? '${option.company} no informa el saldo por este medio. Se mira en su '
              'página.'
        : 'Saldo: $said';
  });

  @override
  Widget build(BuildContext context) {
    final option = widget.option;
    final now = toChurchTime(DateTime.now());
    final month = widget.control.monthOf(option.model, now);
    return SharingBlock(
      title: option.title,
      facts: [
        month.questions == 0
            ? 'Sin preguntas este mes.'
            : '${inDollars(month.cost)} este mes. Preguntas: ${month.questions}. '
                  'Tokens: ${month.tokens}.',
        ?_balance,
      ],
      actions: [
        if (month.questions > 0) ...[
          DayBars(
            name: 'Preguntas',
            values: widget.control.daily(
              option.model,
              now,
              (day) => day.questions,
            ),
          ),
          DayBars(
            name: 'Tokens',
            values: widget.control.daily(
              option.model,
              now,
              (day) => day.tokens,
            ),
          ),
        ],
        if (option.ready)
          OutlinedButton(
            onPressed: busy ? null : _see,
            child: Text(busy ? 'Consultando…' : 'Ver saldo'),
          ),
        if (error case final error?) FormError(error),
      ],
    );
  }
}
