import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'outside_button.dart';

/// A group that a leader made outside. Nobody has to be there to take part.
class WhatsAppGroup extends StatelessWidget {
  const WhatsAppGroup(this.link, {super.key});

  static const help =
      'Crea el grupo en WhatsApp, elige «Invitar mediante enlace» y pégalo '
      'aquí. Lo ven solo las personas que aceptas.';

  final String link;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: AppTheme.panelShape,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        const Text(
          'Hay un grupo de WhatsApp. Entrar es opcional: quienes estén allí '
          'verán tu número de teléfono. Si no entras, sigues participando '
          'igual y te enteras por aquí.',
        ),
        OutsideButton(label: 'Abrir en WhatsApp', link: link),
      ],
    ),
  );
}
