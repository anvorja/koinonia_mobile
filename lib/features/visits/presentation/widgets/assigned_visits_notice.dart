import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/visits_providers.dart';

/// On the home page, only for who has someone to visit.
class AssignedVisitsNotice extends ConsumerWidget {
  const AssignedVisitsNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(assignedVisitsProvider).value?.length ?? 0;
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
                ? 'Una persona espera tu visita'
                : '$waiting personas esperan tu visita',
            style: theme.textTheme.titleMedium,
          ),
          FilledButton(
            onPressed: () => context.go('/perfil/visitas'),
            child: const Text('Ver las visitas'),
          ),
        ],
      ),
    );
  }
}
