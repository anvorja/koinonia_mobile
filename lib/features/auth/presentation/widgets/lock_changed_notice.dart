import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../controllers/auth_controller.dart';
import 'sign_in_button.dart';

/// Why someone who was signed in is not any more.
class LockChangedNotice extends ConsumerWidget {
  const LockChangedNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(lockChangedProvider)) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 28),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Cambió el bloqueo de este celular',
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Alguien agregó o cambió una huella o un rostro, o quitó el '
            'bloqueo. Para protegerte, cerramos tu sesión.',
          ),
          const SizedBox(height: 8),
          const Text(
            'Ingresa otra vez con tu contraseña y, si la tienes, con el código '
            'de 6 números de tu app de autenticación. Si no hiciste ese '
            'cambio, revisa quién más usa tu celular.',
          ),
          const SizedBox(height: 16),
          const SignInButton(),
        ],
      ),
    );
  }
}
