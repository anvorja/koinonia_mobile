import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/volunteering.dart';

/// What is missing before offering oneself, and where it is done.
class VolunteerNeedNotice extends StatelessWidget {
  const VolunteerNeedNotice(
    this.need, {
    super.key,
    this.purpose = 'ofrecerte a servir',
  });

  final VolunteerNeed need;

  /// What this person wants to do.
  final String purpose;

  @override
  Widget build(BuildContext context) {
    final (text, label, path) = switch (need) {
      VolunteerNeed.consent => (
        'Para $purpose, primero activa «Guardar mis datos».',
        'Ir a Privacidad',
        '/perfil/privacidad',
      ),
      VolunteerNeed.adult => (
        'Para $purpose, debes ser mayor de edad. Escribe tu fecha de '
            'nacimiento.',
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
