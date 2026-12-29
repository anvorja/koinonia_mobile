import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../emergency/presentation/widgets/form_buttons.dart';
import '../../domain/entities/learning.dart';

/// The topic and the time of a mentoring.
class TermsForm extends StatefulWidget {
  const TermsForm({
    super.key,
    this.before,
    this.topic = '',
    this.weeks = 4,
    required this.label,
    required this.onSend,
    required this.onClose,
  });

  /// Another field, before these.
  final Widget? before;
  final String topic;
  final int weeks;
  final String label;
  final Future<void> Function(Terms terms) onSend;
  final VoidCallback onClose;

  @override
  State<TermsForm> createState() => _TermsFormState();
}

class _TermsFormState extends State<TermsForm> with Attempt {
  late final _topic = TextEditingController(text: widget.topic);
  late final _weeks = TextEditingController(text: '${widget.weeks}');
  bool _sharesPhone = false;

  @override
  void dispose() {
    _topic.dispose();
    _weeks.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final done = await attempt(
      () => widget.onSend((
        topic: _topic.text,
        weeks: int.tryParse(_weeks.text) ?? 0,
        sharesPhone: _sharesPhone,
      )),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ?widget.before,
      LabeledField(
        label: 'Tema',
        help: 'Por ejemplo: preparar una entrevista. No escribas diagnósticos.',
        controller: _topic,
        maxLength: 300,
        maxLines: 4,
      ),
      LabeledField(
        label: 'Cuántas semanas',
        help: 'Entre 1 y 26.',
        controller: _weeks,
        maxLength: 2,
        keyboardType: TextInputType.number,
      ),
      PhoneCheck(
        value: _sharesPhone,
        onChanged: (checked) => setState(() => _sharesPhone = checked),
      ),
      FormButtons(
        label: widget.label,
        busy: busy,
        error: error,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}

class PhoneCheck extends StatelessWidget {
  const PhoneCheck({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckField(
    label: 'Compartir mi teléfono',
    help: 'Es opcional. Solo se ve mientras dura la mentoría.',
    value: value,
    onChanged: onChanged,
  );
}
