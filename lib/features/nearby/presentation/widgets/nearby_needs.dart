import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/nearby.dart';

/// What is missing before searching.
class NearbyNeeds extends StatelessWidget {
  const NearbyNeeds({super.key, required this.need});

  final NearbyNeed need;

  @override
  Widget build(BuildContext context) {
    final (text, label, path) = switch (need) {
      NearbyNeed.verification || NearbyNeed.home => (
        'Se abre cuando la iglesia verifica tu cuenta.',
        'Verificar mi cuenta',
        '/perfil/verificacion',
      ),
      NearbyNeed.consent => (
        'Para usarlo, permite que la iglesia guarde tus datos.',
        'Privacidad',
        '/perfil/privacidad',
      ),
      NearbyNeed.appear => (
        'Tu casa ya está marcada y nadie la ve. Para ver quién vive cerca, '
            'activa «Aparecer en Cerca de Ti»: así todos se ven entre sí.',
        'Privacidad',
        '/perfil/privacidad',
      ),
      NearbyNeed.profile => (
        'Tu perfil todavía no se muestra. Escribe tu fecha de nacimiento en '
            '«Tus datos»: es para mayores de 18 años.',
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
