import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../domain/entities/trial.dart';
import '../providers/assistant_providers.dart';
import '../widgets/assistant_totals.dart';
import '../widgets/dollars.dart';
import '../widgets/turn_review.dart';
import 'trials_page.dart';

class TrialPage extends StatelessWidget {
  const TrialPage(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Prueba del asistente',
    allowed: (account) => account.technical,
    builder: (_) => _Trial(id),
  );
}

enum _Filter {
  all('Todas'),
  pending('Sin revisar'),
  wrong('Por corregir'),
  company('Llegaron a la IA'),
  local('No llegaron a la IA');

  const _Filter(this.label);

  final String label;

  bool takes(TrialTurn turn) => switch (this) {
    all => true,
    pending => turn.review == Review.pending,
    wrong => turn.review == Review.wrong,
    company => turn.usedCompany,
    local => !turn.usedCompany,
  };
}

class _Trial extends ConsumerStatefulWidget {
  const _Trial(this.id);

  final String id;

  @override
  ConsumerState<_Trial> createState() => _TrialState();
}

class _TrialState extends ConsumerState<_Trial> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    void again() => ref.invalidate(trialProvider(widget.id));
    final reading = ref.watch(trialProvider(widget.id));
    final found = reading.value;
    final shown = [...?found?.turns.where(_filter.takes)];
    return SubPage(
      title: found == null ? 'Prueba del asistente' : trialName(found.trial),
      description: found == null
          ? null
          : 'Costó ${inDollars(found.trial.cost)}. Revisaste '
                '${found.trial.reviewed} de ${found.turns.length}.',
      onRefresh: () async => again(),
      children: switch (reading) {
        AsyncValue(value: final detail?) => [
          const SectionTitle('Preguntas y respuestas'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final each in _Filter.values)
                ChoiceChip(
                  label: Text(each.label),
                  selected: each == _filter,
                  onSelected: (_) => setState(() => _filter = each),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (shown.isEmpty)
            const Text('No hay ninguna así.')
          else
            Panel(
              children: [
                for (final each in shown)
                  TurnReview(each, key: ValueKey(each.id)),
              ],
            ),
          const SizedBox(height: 28),
          const SectionTitle('Cómo le fue'),
          Text('Preguntas en esta prueba: ${detail.trial.asked}'),
          const SizedBox(height: 12),
          AssistantTotals(detail.trial.totals),
          const SizedBox(height: 28),
          ConfirmButton(
            removes: true,
            label: 'Borrar esta prueba',
            message:
                'Se borran sus preguntas, sus respuestas y tus notas. No se '
                'puede deshacer. Lo que costó sigue en el gasto del mes.',
            confirmLabel: 'Borrar',
            onConfirm: () async {
              final navigator = Navigator.of(context);
              final pages = Navigator.of(context, rootNavigator: true);
              await ref.read(assistantRepositoryProvider).eraseTrial(widget.id);
              ref
                ..invalidate(trialsProvider)
                ..invalidate(assistantControlProvider);
              // The dialog closes by itself; then this page has nothing left.
              if (pages != navigator) navigator.pop();
            },
          ),
        ],
        AsyncValue(:final error?, isLoading: false) => [
          ErrorNotice(error: error, onRetry: again),
        ],
        _ => const [LoadingNotice()],
      },
    );
  }
}
