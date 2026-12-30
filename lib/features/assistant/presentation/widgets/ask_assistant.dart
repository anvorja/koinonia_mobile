import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart';
import '../../domain/entities/assistant.dart';
import '../providers/assistant_providers.dart';

const _examples = [
  '¿A qué hora es el culto?',
  '¿Cómo verifico mi cuenta?',
  '¿Quién puede ver mis datos?',
];

/// Asks and shows the answers. Nobody keeps them: they are gone on leaving.
class AskAssistant extends ConsumerStatefulWidget {
  const AskAssistant({
    super.key,
    required this.assistant,
    required this.mayForward,
  });

  final Assistant assistant;

  /// The account that only runs the platform does not ask the church.
  final bool mayForward;

  @override
  ConsumerState<AskAssistant> createState() => _AskAssistantState();
}

class _AskAssistantState extends ConsumerState<AskAssistant> with Attempt {
  static const _min = 2;

  final _text = TextEditingController();
  final _turns = <(String, Answer)>[];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    FocusScope.of(context).unfocus();
    final question = _text.text.trim();
    final done = await attempt(() async {
      final answer = await ref.read(assistantRepositoryProvider).ask(question);
      if (!mounted) return;
      _turns.insert(0, (question, answer));
      _text.clear();
    });
    // It may have been paused just now.
    if (!done && mounted) ref.invalidate(assistantProvider);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (widget.assistant.pausedUntil case final until?)
        _Paused(until)
      else ...[
        LabeledField(
          label: 'Tu pregunta',
          controller: _text,
          help:
              'No escribas nombres, direcciones ni asuntos privados. Para '
              'seguir con lo mismo, escribe «Dame el paso a paso».',
          maxLength: 500,
          maxLines: 5,
        ),
        if (_turns.isEmpty) ...[
          Wrap(
            spacing: 8,
            children: [
              for (final each in _examples)
                ActionChip(
                  label: Text(each),
                  onPressed: busy ? null : () => _text.text = each,
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (error case final error?) FormError(error),
        ListenableBuilder(
          listenable: _text,
          builder: (_, _) => FilledButton(
            onPressed: busy || _text.text.trim().length < _min ? null : _ask,
            child: Text(busy ? 'Buscando la respuesta…' : 'Preguntar'),
          ),
        ),
      ],
      if (_turns.isNotEmpty) ...[
        const SizedBox(height: 24),
        Semantics(
          liveRegion: true,
          child: Panel(
            children: [
              for (final (index, (question, answer)) in _turns.indexed)
                _Turn(
                  key: ValueKey(_turns.length - index),
                  question: question,
                  answer: answer,
                  mayForward: widget.mayForward,
                ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 24),
      Text(
        'Solo muestra textos que la iglesia aprobó. Cuando no lo tiene claro, '
        '${widget.assistant.title}, de ${widget.assistant.company}, elige cuál '
        'responde tu pregunta y puede equivocarse: si es importante, pregunta '
        'a una persona. Koinonía no guarda lo que preguntas aquí.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

/// Only the questions wait: the number for a danger is still here.
class _Paused extends StatelessWidget {
  const _Paused(this.until);

  final DateTime until;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        const SectionTitle('El asistente está en pausa'),
        const Text(
          'Escribiste varias veces algo que no se responde aquí. Lo demás de Koinonía funciona igual.',
        ),
        Text(
          'Podrás volver a preguntar: ${formatDay(until)}, '
          '${formatTime(until)}',
        ),
        const Text('Si tú u otra persona está en peligro, llama al 123.'),
        const _Call(),
      ],
    ),
  );
}

class _Call extends StatelessWidget {
  const _Call();

  @override
  Widget build(BuildContext context) => const OutsideButton(
    label: 'Llamar al 123',
    link: 'tel:123',
    failure: 'No pudimos abrir el teléfono. Marca 123.',
  );
}

/// A line of an approved text with a link, such as «Instagram: https://…».
final _link = RegExp(r'^(.+): (https://\S+)$', multiLine: true);

class _Turn extends StatelessWidget {
  const _Turn({
    super.key,
    required this.question,
    required this.answer,
    required this.mayForward,
  });

  final String question;
  final Answer answer;
  final bool mayForward;

  @override
  Widget build(BuildContext context) => SharingBlock(
    title: question,
    facts: [
      answer.text,
      if (answer.source case final source?) 'Lo dice: $source',
    ],
    actions: [
      for (final link in _link.allMatches(answer.text))
        OutsideButton(
          label: link[1]!,
          link: link[2]!,
          failure: 'No pudimos abrir ${link[1]}.',
        ),
      if (answer.kind == AnswerKind.danger) const _Call(),
      if (answer.kind == AnswerKind.advice && mayForward)
        OutlinedButton(
          onPressed: () => context.go('/inicio/oracion/mias'),
          child: const Text('Escribirle a los pastores'),
        ),
      if (answer.kind == AnswerKind.unknown && mayForward) _Forward(question),
    ],
  );
}

/// Nothing reaches a person unless whoever asked wants it.
class _Forward extends StatefulWidget {
  const _Forward(this.question);

  final String question;

  @override
  State<_Forward> createState() => _ForwardState();
}

class _ForwardState extends State<_Forward> with Attempt {
  bool _sent = false;

  Future<void> _send() async {
    final done = await attempt(
      () => changeAssistant(
        context,
        (assistant) => assistant.sendToPerson(widget.question),
      ),
    );
    if (done && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) => _sent
      ? Semantics(
          liveRegion: true,
          child: const Text('Enviada. Te llegará un aviso con la respuesta.'),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const Text('La leen los pastores y la secretaría, con tu nombre.'),
            OutlinedButton(
              onPressed: busy ? null : _send,
              child: Text(
                busy ? 'Enviando…' : 'Enviar a una persona de la iglesia',
              ),
            ),
            if (error case final error?) FormError(error),
          ],
        );
}
