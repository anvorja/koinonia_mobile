import 'package:flutter/material.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/assistant_control.dart';
import '../providers/assistant_providers.dart';

class AssistantSettings extends StatefulWidget {
  const AssistantSettings({super.key, required this.control});

  final AssistantControl control;

  @override
  State<AssistantSettings> createState() => _AssistantSettingsState();
}

class _AssistantSettingsState extends State<AssistantSettings> with Attempt {
  late bool _open = widget.control.open;
  late bool _testing = widget.control.testing;
  late String _model = widget.control.model;
  late final _dollars = TextEditingController(
    text: '${widget.control.dollars}',
  );

  @override
  void dispose() {
    _dollars.dispose();
    super.dispose();
  }

  /// Null while what is written is not a valid limit.
  int? get _most => switch (int.tryParse(_dollars.text.trim())) {
    final most? when most >= 1 && most <= AssistantControl.maxDollars => most,
    _ => null,
  };

  bool get _changed =>
      _open != widget.control.open ||
      _testing != widget.control.testing ||
      _model != widget.control.model ||
      _most != widget.control.dollars;

  Future<void> _save(int most) async {
    FocusScope.of(context).unfocus();
    await attempt(
      () => changeAssistant(
        context,
        (assistant) => assistant.configure(
          widget.control,
          open: _open,
          model: _model,
          dollars: most,
          testing: _testing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocked = widget.control.blockedWith(_model);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioGroup<String>(
          groupValue: _model,
          onChanged: (model) => setState(() => _model = model ?? _model),
          child: Panel(
            children: [
              for (final each in widget.control.options)
                RadioListTile<String>(
                  value: each.model,
                  title: Text(each.title),
                  subtitle: Text(
                    [
                      'De ${each.company}.',
                      each.ready ? 'Clave puesta.' : 'Falta la clave.',
                      if (each.balance case final balance?) 'Saldo: $balance.',
                    ].join(' '),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        LabeledField(
          label: 'Tope del mes, en dólares',
          controller: _dollars,
          help: 'De 1 a ${AssistantControl.maxDollars}, sin decimales.',
          keyboardType: TextInputType.number,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _open,
          // It can always be closed.
          onChanged: _open || blocked == null
              ? (open) => setState(() => _open = open)
              : null,
          title: const Text('Abierto a la comunidad'),
          subtitle: Text(
            blocked ??
                'Mientras esté cerrado, solo tú puedes preguntar, para '
                    'probarlo.',
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _testing,
          onChanged: (testing) => setState(() => _testing = testing),
          title: const Text('Modo de prueba'),
          subtitle: Text(
            _testing
                ? 'Solo para ti: preguntas sin límites ni pausas, y todo queda '
                      'guardado en «Pruebas». No escribas datos de personas '
                      'reales. El tope de dinero sigue.'
                : 'Te aplican los mismos límites y pausas que a los demás, y no '
                      'se guarda lo que preguntas. Enciéndelo para probar.',
          ),
        ),
        const SizedBox(height: 12),
        if (error case final error?) FormError(error),
        ListenableBuilder(
          listenable: _dollars,
          builder: (_, _) {
            final most = _most;
            return FilledButton(
              onPressed: busy || most == null || !_changed
                  ? null
                  : () => _save(most),
              child: Text(busy ? 'Guardando…' : 'Guardar cambios'),
            );
          },
        ),
      ],
    );
  }
}
