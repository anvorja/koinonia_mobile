import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/family.dart';

/// What is missing before taking part.
class FamilyNeeds extends StatelessWidget {
  const FamilyNeeds({super.key, required this.need});

  final FamilyNeed need;

  @override
  Widget build(BuildContext context) {
    final (text, label, path) = switch (need) {
      FamilyNeed.verification => (
        'Se abre cuando la iglesia verifica tu cuenta.',
        'Verificar mi cuenta',
        '/perfil/verificacion',
      ),
      FamilyNeed.consent => (
        'Para usarlo, permite que la iglesia guarde tus datos.',
        'Privacidad',
        '/perfil/privacidad',
      ),
      FamilyNeed.adult => (
        'Es para mayores de 18 años. Escribe tu fecha de nacimiento en «Tus '
            'datos» para seguir.',
        'Tus datos',
        '/perfil/datos',
      ),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(text),
          OutlinedButton(onPressed: () => context.go(path), child: Text(label)),
        ],
      ),
    );
  }
}
