import 'package:flutter/material.dart';

import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../providers/emergency_providers.dart';

/// Starts an emergency. The alert reaches everyone, so it asks twice.
class OpenForm extends StatefulWidget {
  const OpenForm({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  State<OpenForm> createState() => _OpenFormState();
}

class _OpenFormState extends State<OpenForm> {
  final _title = TextEditingController();
  final _zone = TextEditingController();
  final _closed = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _zone.dispose();
    _closed.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    await changeEmergency(
      context,
      (repository) => repository.open((
        title: _title.text,
        zone: _zone.text,
        closedZones: _closed.text,
        message: _message.text,
      )),
    );
    if (mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Qué pasa',
        help: 'Por ejemplo: creciente del río Cauca.',
        controller: _title,
        maxLength: 80,
      ),
      LabeledField(
        label: 'Dónde',
        help: 'Barrios o sectores afectados.',
        controller: _zone,
        maxLength: 160,
        maxLines: 3,
      ),
      LabeledField(
        label: 'Zonas cerradas (opcional)',
        help: 'Lugares a donde nadie debe entrar.',
        controller: _closed,
        maxLength: 300,
        maxLines: 4,
      ),
      LabeledField(
        label: 'Qué debe hacer la comunidad',
        help: 'Es el primer mensaje que van a leer.',
        controller: _message,
        maxLength: 600,
        maxLines: 6,
      ),
      ConfirmButton(
        label: 'Activar y avisar a todos',
        message:
            'Llega un aviso a toda la comunidad verificada, también a quienes '
            'silenciaron los demás avisos. No lo uses para probar.',
        confirmLabel: 'Sí, activar',
        onConfirm: _open,
      ),
      OutlinedButton(onPressed: widget.onClose, child: const Text('Cancelar')),
    ],
  );
}
