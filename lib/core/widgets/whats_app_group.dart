import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'labeled_field.dart';

/// A group that a leader made outside. Nobody has to be there to take part.
class WhatsAppGroup extends StatefulWidget {
  const WhatsAppGroup(this.link, {super.key});

  static const help =
      'Crea el grupo en WhatsApp, elige «Invitar mediante enlace» y pégalo '
      'aquí. Lo ven solo las personas que aceptas.';

  final String link;

  @override
  State<WhatsAppGroup> createState() => _WhatsAppGroupState();
}

class _WhatsAppGroupState extends State<WhatsAppGroup> {
  bool _failed = false;

  Future<void> _open() async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(widget.link),
        mode: LaunchMode.externalApplication,
      );
    } on Exception {
      // Said below.
    }
    if (mounted) setState(() => _failed = !opened);
  }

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
        OutlinedButton(
          onPressed: _open,
          child: const Text('Abrir en WhatsApp'),
        ),
        if (_failed) const FormError('No pudimos abrir WhatsApp.'),
      ],
    ),
  );
}
