import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/auth_controller.dart';

/// For who runs the platform: what this page is for them, and where they
/// change it.
class WatchNotice extends ConsumerWidget {
  const WatchNotice({super.key, this.desk, this.here = false});

  /// They may take things down in this same page.
  final bool here;

  final ({String path, String label})? desk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(watchingProvider)) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            'Ves lo mismo que la comunidad, sin participar. ${switch (desk) {
              null when here => 'Si algo no debería estar, quítalo y escribe el motivo.',
              null => 'Si algo no debería estar, avísales a los pastores o a la secretaría.',
              _ => 'Para corregir algo, abre su sección.',
            }}',
          ),
          if (desk case final desk?)
            OutlinedButton(
              onPressed: () => context.go(desk.path),
              child: Text(desk.label),
            ),
        ],
      ),
    );
  }
}
