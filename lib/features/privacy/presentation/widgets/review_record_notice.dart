import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/privacy_providers.dart';

/// For someone the church registered, until they look at their data once.
class ReviewRecordNotice extends ConsumerWidget {
  const ReviewRecordNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(reviewPendingProvider).value != true) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 40),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revisa tus datos', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'La iglesia ya registró algunos. Mira si están bien y decide qué '
            'quieres cambiar.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/perfil/datos'),
            child: const Text('Revisar mis datos'),
          ),
        ],
      ),
    );
  }
}
