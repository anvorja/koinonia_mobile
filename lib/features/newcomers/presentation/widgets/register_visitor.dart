import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/newcomer.dart';
import '../providers/newcomers_providers.dart';
import 'reach_fields.dart';

/// For someone who visits the church and does not use the application.
class RegisterVisitor extends StatefulWidget {
  const RegisterVisitor({super.key});

  @override
  State<RegisterVisitor> createState() => _RegisterVisitorState();
}

class _RegisterVisitorState extends State<RegisterVisitor>
    with AutomaticKeepAliveClientMixin, Attempt {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  Channel? _channel;
  Set<Interest> _interests = const {};
  bool _allowed = false;
  bool _open = false;

  @override
  bool get wantKeepAlive => _open;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _close() {
    setState(() {
      _open = _allowed = false;
      _channel = null;
      _interests = const {};
      error = null;
      _name.clear();
      _phone.clear();
    });
    updateKeepAlive();
  }

  Future<void> _send() async {
    final channel = _channel;
    if (channel == null) {
      setState(() => error = 'Elige cómo prefiere que le contacten.');
      return;
    }
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeNewcomers(
        context,
        (newcomers) => newcomers.register(
          _name.text.trim(),
          Reach(channel: channel, phone: _phone.text, interests: _interests),
          allowed: _allowed,
        ),
      ),
    );
    if (done && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final go = FilledButton.styleFrom(
      backgroundColor: AppTheme.go,
      foregroundColor: AppTheme.onGo,
    );
    if (!_open) {
      return Align(
        alignment: Alignment.centerLeft,
        child: FilledButton(
          style: go,
          onPressed: () {
            setState(() => _open = true);
            updateKeepAlive();
          },
          child: const Text('Registrar a un visitante'),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Nombre',
          controller: _name,
          maxLength: 80,
          capitalization: TextCapitalization.words,
        ),
        ReachFields(
          channelLabel: '¿Cómo prefiere que le contacten?',
          interestsLabel: 'Qué le interesa (opcional)',
          channel: _channel,
          phone: _phone,
          interests: _interests,
          onChannel: (channel) => setState(() {
            _channel = channel;
            error = null;
          }),
          onInterests: (interests) => setState(() => _interests = interests),
        ),
        CheckField(
          label: 'Es mayor de edad y me dio permiso',
          help:
              'Para guardar estos datos y contactarle. Sin su permiso no se '
              'registra.',
          value: _allowed,
          onChanged: (allowed) => setState(() {
            _allowed = allowed;
            error = null;
          }),
        ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              style: go,
              onPressed: busy ? null : _send,
              child: Text(busy ? 'Guardando…' : 'Registrar'),
            ),
            OutlinedButton(
              onPressed: busy ? null : _close,
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}
