import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../providers/emergency_providers.dart';
import 'form_buttons.dart';

class PublishForm extends StatefulWidget {
  const PublishForm({super.key, required this.id, required this.onClose});

  final String id;
  final VoidCallback onClose;

  @override
  State<PublishForm> createState() => _PublishFormState();
}

class _PublishFormState extends State<PublishForm> with Attempt {
  final _text = TextEditingController();
  final _source = TextEditingController();
  final _link = TextEditingController();
  bool _official = false;
  bool _tellAll = false;

  @override
  void dispose() {
    _text.dispose();
    _source.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final done = await attempt(
      () => changeEmergency(
        context,
        (repository) => repository.publish(widget.id, (
          text: _text.text,
          official: _official,
          source: _source.text,
          link: _link.text,
          tellAll: _tellAll,
        )),
      ),
    );
    if (done && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Mensaje',
        help: 'Lo lee toda la comunidad. No nombres a quien pidió ayuda.',
        controller: _text,
        maxLength: 600,
        maxLines: 6,
      ),
      CheckField(
        label: 'Es de una entidad oficial',
        help: 'Márcalo solo si lo leíste en su canal oficial.',
        value: _official,
        onChanged: (checked) => setState(() => _official = checked),
      ),
      if (_official) ...[
        LabeledField(
          label: 'Qué entidad',
          help: 'Por ejemplo: Bomberos de Cali.',
          controller: _source,
          maxLength: 80,
        ),
        LabeledField(
          label: 'Enlace (opcional)',
          help: 'Debe empezar por https://',
          controller: _link,
          maxLength: 300,
          keyboardType: TextInputType.url,
          capitalization: TextCapitalization.none,
          autocorrect: false,
        ),
      ],
      CheckField(
        label: 'Enviar también un aviso a todos',
        help: 'Úsalo solo si es urgente que lo lean.',
        value: _tellAll,
        onChanged: (checked) => setState(() => _tellAll = checked),
      ),
      FormButtons(
        label: 'Publicar',
        busy: busy,
        error: error,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
