import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/family_providers.dart';

/// On the home page, only while someone waits for an answer.
class FamilyNotice extends ConsumerWidget {
  const FamilyNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(waitingFamilyProvider).value ?? 0;
    if (waiting == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            waiting == 1
                ? 'Tienes una solicitud de familia u hogar'
                : 'Tienes $waiting solicitudes de familia u hogar',
            style: theme.textTheme.titleMedium,
          ),
          FilledButton(
            onPressed: () => context.go('/perfil/familia'),
            child: const Text('Ver y responder'),
          ),
        ],
      ),
    );
  }
}
