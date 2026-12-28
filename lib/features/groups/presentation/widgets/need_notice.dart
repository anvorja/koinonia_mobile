import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/group.dart';

/// What is missing before joining or proposing, and where it is done.
class NeedNotice extends StatelessWidget {
  const NeedNotice(this.need, {super.key});

  final GroupNeed need;

  @override
  Widget build(BuildContext context) {
    final (text, label, path) = switch (need) {
      GroupNeed.consent => (
        'Para entrar a un grupo o proponer uno, primero activa «Guardar mis '
            'datos».',
        'Ir a Privacidad',
        '/perfil/privacidad',
      ),
      GroupNeed.adult => (
        'Los grupos se reúnen en casas, por eso son para mayores de edad. '
            'Escribe tu fecha de nacimiento.',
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
