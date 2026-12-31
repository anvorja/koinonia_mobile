import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/link_row.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../providers/assistant_providers.dart';
import '../widgets/assistant_guard.dart';
import '../widgets/assistant_keys.dart';
import '../widgets/assistant_settings.dart';
import '../widgets/assistant_spend.dart';

/// Who answers, how much it may cost and how much it has cost.
class AssistantControlPage extends StatelessWidget {
  const AssistantControlPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: 'Manejar el asistente',
    allowed: (account) => account.technical,
    builder: (_) => const _Control(),
  );
}

class _Control extends ConsumerWidget {
  const _Control();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void again() => ref.invalidate(assistantControlProvider);
    return SubPage(
      title: 'Manejar el asistente',
      description:
          'Quién responde, cuánto puede costar, cuánto ha costado y qué ha '
          'rechazado.',
      onRefresh: () async => again(),
      children: switch (ref.watch(assistantControlProvider)) {
        AsyncValue(value: final control?) => [
          const SectionTitle('Quién responde'),
          AssistantSettings(key: ValueKey(control.version), control: control),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.go('/inicio/asistente'),
            child: const Text('Probarlo'),
          ),
          const SizedBox(height: 28),
          const SectionTitle('Pruebas'),
          Panel(
            children: [
              LinkRow(
                icon: Icons.checklist,
                title: 'Ver las pruebas',
                text:
                    'Lo que preguntas en modo de prueba, para corregir las '
                    'respuestas',
                onTap: () =>
                    context.push('/perfil/administracion/asistente/pruebas'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const SectionTitle('Claves'),
          AssistantKeys(control.options),
          const SizedBox(height: 28),
          const SectionTitle('Gasto de este mes'),
          AssistantSpend(control),
          const SizedBox(height: 28),
          const SectionTitle('Cómo se cuida'),
          AssistantGuard(control),
        ],
        AsyncValue(:final error?, isLoading: false) => [
          ErrorNotice(error: error, onRetry: again),
        ],
        _ => const [LoadingNotice()],
      },
    );
  }
}
