import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/volunteering.dart';

/// What is missing before offering oneself, and where it is done.
class VolunteerNeedNotice extends StatelessWidget {
  const VolunteerNeedNotice(this.need, {super.key});

  final VolunteerNeed need;

  @override
  Widget build(BuildContext context) {
    final (text, label, path) = switch (need) {
      VolunteerNeed.consent => (
        'Para ofrecerte a servir, primero activa «Guardar mis datos».',
        'Ir a Privacidad',
        '/perfil/privacidad',
      ),
      VolunteerNeed.adult => (
        'Por ahora solo se ofrecen personas mayores de edad. Escribe tu fecha '
            'de nacimiento.',
        'Ir a Tus datos',
        '/perfil/datos',
      ),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(text),
          OutlinedButton(onPressed: () => context.go(path), child: Text(label)),
        ],
      ),
    );
  }
}
