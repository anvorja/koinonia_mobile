import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/planner_providers.dart';

/// Said to everyone and to nobody in particular. Nobody has to answer.
class OpenCallCard extends ConsumerWidget {
  const OpenCallCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areas = ref.watch(openCallsProvider).value ?? const [];
    if (areas.isEmpty) return const SizedBox.shrink();
    final named = areas.length == 1
        ? areas.single
        : '${areas.sublist(0, areas.length - 1).join(', ')} o ${areas.last}';
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 24),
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
            '¿Te gustaría ofrecer tu hogar?',
            style: theme.textTheme.titleMedium,
          ),
          Text(
            'La iglesia busca casas para reunirse cerca de $named. Si quieres '
            'y puedes, cuéntanos.',
          ),
          OutlinedButton(
            onPressed: () => context.go('/inicio/grupos/mi-casa'),
            child: const Text('Ver cómo funciona'),
          ),
        ],
      ),
    );
  }
}
