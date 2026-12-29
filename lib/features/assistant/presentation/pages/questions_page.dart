import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../providers/assistant_providers.dart';

/// What the assistant did not know and someone wanted a person to answer.
class QuestionsPage extends StatelessWidget {
  const QuestionsPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.questions.label,
    allowed: OfficeWork.questions.isFor,
    builder: (_) => const _Desk(),
  );
}

class _Desk extends ConsumerWidget {
  const _Desk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void again() => ref.invalidate(receivedQuestionsProvider);
    return SubPage(
      title: OfficeWork.questions.label,
      description:
          'Lo que el asistente no supo responder y la persona quiso '
          'enviarles. Se borra 90 días después de responder.',
      onRefresh: () async => again(),
      children: [
        AsyncSection(
          value: ref.watch(receivedQuestionsProvider),
          empty: 'No hay preguntas por responder.',
          onRetry: again,
          builder: (questions) => Panel(
            children: [
              for (final each in questions)
                SharingBlock(
                  key: ValueKey((each.id, each.version)),
                  title: each.text,
                  standing: each.name ?? 'Alguien de la comunidad',
                  facts: [
                    if (each.answer case final answer?) 'Respuesta: $answer',
                  ],
                  actions: [
                    if (each.answer == null)
                      TextAction(
                        label: 'Responder',
                        field: 'Tu respuesta',
                        help: 'Le llega un aviso. Después no se puede cambiar.',
                        send: 'Responder',
                        onSend: (words) => changeAssistant(
                          context,
                          (assistant) => assistant.answer(each, words),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
