import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/newcomer.dart';
import '../providers/newcomers_providers.dart';
import 'reach_fields.dart';

/// Without [company] it asks for the first time.
class AskCompany extends StatefulWidget {
  const AskCompany({super.key, this.company, this.phone, this.onClose});

  final Company? company;

  /// The one that the person already wrote in their data.
  final String? phone;
  final VoidCallback? onClose;

  @override
  State<AskCompany> createState() => _AskCompanyState();
}

class _AskCompanyState extends State<AskCompany> with Attempt {
  late final _phone = TextEditingController(
    text: widget.company?.reach.phone ?? widget.phone,
  );
  late final _message = TextEditingController(text: widget.company?.message);
  late Channel? _channel = widget.company?.reach.channel;
  late Set<Interest> _interests = widget.company?.reach.interests ?? const {};
  late bool _adult = widget.company != null;

  @override
  void dispose() {
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final channel = _channel;
    if (channel == null) {
      setState(() => error = 'Elige cómo prefieres que te contactemos.');
      return;
    }
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeNewcomers(
        context,
        (newcomers) => newcomers.ask(
          Reach(channel: channel, phone: _phone.text, interests: _interests),
          _message.text.trim(),
          adult: _adult,
        ),
      ),
    );
    if (done) widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ReachFields(
        channelLabel: '¿Cómo prefieres que te contactemos?',
        interestsLabel: 'Qué te interesa (opcional)',
        channel: _channel,
        phone: _phone,
        interests: _interests,
        onChannel: (channel) => setState(() {
          _channel = channel;
          error = null;
        }),
        onInterests: (interests) => setState(() => _interests = interests),
      ),
      LabeledField(
        label: 'Mensaje (opcional)',
        controller: _message,
        maxLength: 300,
        maxLines: 5,
        help:
            'Lo lee solo quien te acompañe. No hace falta contar nada privado.',
      ),
      if (widget.company == null)
        CheckField(
          label: 'Soy mayor de edad',
          help: 'Si no, pídelo con el adulto que te representa.',
          value: _adult,
          onChanged: (adult) => setState(() {
            _adult = adult;
            error = null;
          }),
        ),
      if (error case final error?) FormError(error),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.go,
              foregroundColor: AppTheme.onGo,
            ),
            onPressed: busy ? null : _send,
            child: Text(
              busy
                  ? 'Enviando…'
                  : widget.company == null
                  ? 'Pedir que me acompañen'
                  : 'Guardar',
            ),
          ),
          if (widget.onClose case final close?)
            OutlinedButton(
              onPressed: busy ? null : close,
              child: const Text('Volver'),
            ),
        ],
      ),
    ],
  );
}
