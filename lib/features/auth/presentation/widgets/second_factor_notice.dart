import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'sign_in_button.dart';

/// Shown while the roles of the person wait for a second factor.
class SecondFactorNotice extends StatelessWidget {
  const SecondFactorNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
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
              'Confirma que eres tú',
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tu rol te permite cuidar información de otras personas. Para '
            'usarlo, confirma tu ingreso con el código de tu app de '
            'autenticación. Se hace en cada dispositivo: si ya confirmaste en '
            'la página web, falta hacerlo aquí.',
          ),
          const SizedBox(height: 8),
          const Text(
            'Si todavía no configuraste esa app, hazlo primero en la página '
            'web, desde tu perfil.',
          ),
          const SizedBox(height: 16),
          const SignInButton(secondFactor: true),
        ],
      ),
    );
  }
}
