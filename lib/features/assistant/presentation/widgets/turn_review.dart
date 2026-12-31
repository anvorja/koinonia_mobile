import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/trial.dart';
import '../providers/assistant_providers.dart';
import 'dollars.dart';

/// A question of a trial, to say whether its answer is good.
class TurnReview extends StatefulWidget {
  const TurnReview(this.turn, {super.key});

  final TrialTurn turn;

  @override
  State<TurnReview> createState() => _TurnReviewState();
}

class _TurnReviewState extends State<TurnReview> with Attempt {
  final _note = TextEditingController();
  bool _writing = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<bool> _save(Review review, String? note) => attempt(
    () => changeAssistant(
      context,
      (assistant) => assistant.review(widget.turn.id, review, note),
    ),
  );

  /// The same mark again takes it away. The correction is not lost on the way.
  Future<void> _mark(Review review) => _save(
    widget.turn.review == review ? Review.pending : review,
    widget.turn.note,
  );

  Future<void> _correct() async {
    FocusScope.of(context).unfocus();
    final note = _note.text.trim();
    final done = await _save(Review.wrong, note.isEmpty ? null : note);
    if (done && mounted) setState(() => _writing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final turn = widget.turn;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final seconds = (turn.company.inMilliseconds / 1000)
        .toStringAsFixed(1)
        .replaceFirst('.', ',');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(
            '${formatTime(toChurchTime(turn.askedAt))} ${turn.ending}'
            '${turn.usedCompany ? ': $seconds s, ${inDollars(turn.cost)}' : ''}',
            style: quiet,
          ),
          Text(turn.question, style: theme.textTheme.titleMedium),
          Text(turn.answer),
          if (turn.source case final source?)
            Text('Según $source', style: quiet),
          if (turn.note case final note? when !_writing)
            Text('Debía responder: $note'),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _Mark(
                label: 'Correcta',
                icon: Icons.check,
                on: turn.review == Review.good,
                color: theme.colorScheme.secondary,
                onPressed: busy ? null : () => _mark(Review.good),
              ),
              _Mark(
                label: 'Por corregir',
                icon: Icons.close,
                on: turn.review == Review.wrong,
                color: theme.colorScheme.error,
                onPressed: busy ? null : () => _mark(Review.wrong),
              ),
              if (turn.review == Review.wrong && !_writing)
                OutlinedButton(
                  onPressed: () => setState(() {
                    _note.text = turn.note ?? '';
                    _writing = true;
                  }),
                  child: Text(
                    turn.note == null
                        ? 'Escribir la corrección'
                        : 'Editar la corrección',
                  ),
                ),
            ],
          ),
          if (turn.review == Review.wrong && _writing) ...[
            LabeledField(
              label: '¿Qué debía responder?',
              controller: _note,
              maxLines: 6,
              maxLength: 1000,
            ),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                FilledButton(
                  onPressed: busy ? null : _correct,
                  child: Text(busy ? 'Guardando…' : 'Guardar corrección'),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _writing = false),
                  child: const Text('Volver'),
                ),
              ],
            ),
          ],
          if (error case final error?) FormError(error),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({
    required this.label,
    required this.icon,
    required this.on,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool on;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    child: OutlinedButton.icon(
      style: on
          ? OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color, width: 2),
            )
          : null,
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    ),
  );
}
