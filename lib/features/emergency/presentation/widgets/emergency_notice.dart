import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/emergency_providers.dart';

/// On the home page, only while there is one.
class EmergencyNotice extends ConsumerWidget {
  const EmergencyNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(emergenciesProvider).value?.open ?? const [];
    if (open.isEmpty) return const SizedBox.shrink();
    final called = ref.watch(emergencyTasksProvider).value?.isNotEmpty ?? false;
    final theme = Theme.of(context);
    final what = called
        ? 'Te necesitan para ayudar a alguien.'
        : open.first.answer == null
        ? 'Cuéntanos si estás bien.'
        : 'Mira las novedades.';
    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.error, width: 2),
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            'Emergencia: ${open.map((each) => each.title).join('; ')}',
            style: theme.textTheme.titleMedium,
          ),
          Text('$what Si hay peligro, llama al 123.'),
          FilledButton(
            onPressed: () => context.go('/inicio/emergencias'),
            child: const Text('Abrir Emergencias'),
          ),
        ],
      ),
    );
  }
}
