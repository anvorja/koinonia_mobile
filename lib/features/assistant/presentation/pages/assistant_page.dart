import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock;
import '../../domain/entities/assistant.dart';
import '../providers/assistant_providers.dart';
import '../widgets/activate_assistant.dart';
import '../widgets/ask_assistant.dart';

/// Answers with what the church approved, and nothing else.
class AssistantPage extends ConsumerWidget {
  const AssistantPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(authControllerProvider).value;
    final reading = account == null ? null : ref.watch(assistantProvider);
    void again() => ref.invalidate(assistantProvider);
    return SubPage(
      title: 'Asistente',
      description:
          'Responde preguntas sobre Koinonía y la iglesia, solo con lo que la '
          'iglesia ya aprobó.',
      onRefresh: () async => again(),
      children: switch (reading) {
        null => const [Text('Ingresa con tu cuenta para continuar.')],
        AsyncValue(value: final assistant?) => [
          switch (assistant.need) {
            AssistantNeed.closed => const _Closed(),
            AssistantNeed.consent => ActivateAssistant(
              company: assistant.company,
            ),
            null => AskAssistant(
              assistant: assistant,
              mayForward: !account!.technical,
            ),
          },
          if (assistant.requests.isNotEmpty) ...[
            const SizedBox(height: 28),
            const SectionTitle('Lo que enviaste a la iglesia'),
            Panel(
              children: [
                for (final each in assistant.requests)
                  SharingBlock(
                    title: each.text,
                    facts: [each.answer ?? 'Todavía no te responden.'],
                    actions: [
                      if (each.answer == null)
                        ConfirmButton(
                          label: 'Retirar pregunta',
                          message: 'La borramos y nadie más la lee.',
                          confirmLabel: 'Sí, retirarla',
                          removes: true,
                          onConfirm: () => changeAssistant(
                            context,
                            (assistant) => assistant.withdraw(each.id),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ],
        AsyncValue(:final error?, isLoading: false) => [
          ErrorNotice(error: error, onRetry: again),
        ],
        _ => const [LoadingNotice()],
      },
    );
  }
}

class _Closed extends StatelessWidget {
  const _Closed();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      const SectionTitle('Todavía no está abierto'),
      const Text(
        'Mientras tanto, el manual explica paso a paso cómo usar Koinonía.',
      ),
      OutlinedButton(
        onPressed: () => context.go('/perfil/manual'),
        child: const Text('Abrir el manual'),
      ),
    ],
  );
}
