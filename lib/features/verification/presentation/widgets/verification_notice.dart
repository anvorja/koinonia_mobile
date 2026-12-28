import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/declaration_providers.dart';

/// On the home page of who is not in the community yet.
class VerificationNotice extends ConsumerWidget {
  const VerificationNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = ref.watch(ownDeclarationProvider);
    if (!own.hasValue) return const SizedBox.shrink();
    final (text, action) = switch (own.value) {
      null => (
        '¿Ya asistes a la iglesia? Envía tus datos y la oficina confirmará '
            'tu cuenta.',
        'Pedir la verificación',
      ),
      final sent when sent.rejected => (
        'La oficina respondió: todavía no pudo confirmar tu cuenta.',
        'Leer la respuesta',
      ),
      _ => (
        'La oficina ya recibió tus datos y los está revisando.',
        'Ver lo que envié',
      ),
    };
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 40),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Verificar tu cuenta',
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          Text(text),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/perfil/verificacion'),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
