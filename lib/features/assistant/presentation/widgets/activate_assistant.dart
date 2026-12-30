import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/policy_button.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart' show goStyle;
import '../providers/assistant_providers.dart';

/// The question leaves the church, so the person decides it before.
class ActivateAssistant extends ConsumerWidget {
  const ActivateAssistant({super.key, required this.company});

  final String company;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final privacy = ref.watch(privacyProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        const SectionTitle('Antes de empezar'),
        Text(
          'Tu pregunta la responde un programa de $company, una empresa de '
          'fuera de la iglesia. ${Purpose.assistant.text}',
        ),
        const Text(
          'Puede equivocarse. No da consejo de doctrina ni de salud, y no '
          'atiende emergencias.',
        ),
        const PolicyButton(),
        switch (privacy) {
          AsyncValue(value: final privacy?) => ActionButton(
            label: 'Activar el asistente',
            style: goStyle(),
            onPressed: () => _activate(context, privacy),
          ),
          AsyncValue(:final error?, isLoading: false) => ErrorNotice(
            error: error,
            onRetry: () => ref.invalidate(privacyProvider),
          ),
          _ => const LoadingNotice(),
        },
      ],
    );
  }

  Future<void> _activate(BuildContext context, Privacy privacy) async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container
          .read(privacyRepositoryProvider)
          .decide(
            Purpose.assistant,
            granted: true,
            policyVersion: privacy.policyVersion,
          );
    } finally {
      container
        ..invalidate(privacyProvider)
        ..invalidate(assistantProvider);
    }
  }
}
