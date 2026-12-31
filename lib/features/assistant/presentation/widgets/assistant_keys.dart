import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/assistant_control.dart';
import '../providers/assistant_providers.dart';

/// They are written once: nobody can read them again, not even here.
class AssistantKeys extends StatelessWidget {
  const AssistantKeys(this.options, {super.key});

  final List<ModelOption> options;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Panel(
          children: [
            for (final each in options) _Key(each, key: ValueKey(each.model)),
          ],
        ),
        Text(
          'Se guardan cifradas y no se vuelven a mostrar. Pon también un '
          'límite de gasto en la página de cada empresa.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Key extends StatefulWidget {
  const _Key(this.option, {super.key});

  final ModelOption option;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> with Attempt {
  final _written = TextEditingController();
  bool _writing = false;

  @override
  void dispose() {
    _written.dispose();
    super.dispose();
  }

  void _close() {
    // The key does not stay in the phone after saving or leaving.
    _written.clear();
    setState(() {
      _writing = false;
      error = null;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeAssistant(
        context,
        (assistant) =>
            assistant.putKey(widget.option.model, _written.text.trim()),
      ),
    );
    if (done && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final ModelOption(:model, :company, :title, :ready, :keyEnding, :keySince) =
        widget.option;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(company, style: Theme.of(context).textTheme.titleMedium),
          Text(
            !ready
                ? 'Sin clave.'
                : keyEnding != null && keySince != null
                ? 'Termina en $keyEnding. Puesta el '
                      '${formatDate(toChurchTime(keySince))}.'
                : 'Clave puesta.',
          ),
          if (_writing) ...[
            LabeledField(
              label: 'Clave de $company',
              controller: _written,
              secret: true,
              help:
                  'Le preguntamos a la empresa si sirve antes de guardarla. No '
                  'gasta saldo.',
            ),
            if (error case final error?) FormError(error),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                ListenableBuilder(
                  listenable: _written,
                  builder: (_, _) => FilledButton(
                    onPressed: busy || _written.text.trim().isEmpty
                        ? null
                        : _save,
                    child: Text(busy ? 'Comprobando…' : 'Guardar clave'),
                  ),
                ),
                OutlinedButton(
                  onPressed: busy ? null : _close,
                  child: const Text('Volver'),
                ),
              ],
            ),
          ] else
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                OutlinedButton(
                  onPressed: () => setState(() => _writing = true),
                  child: Text(
                    ready ? 'Cambiar clave' : 'Poner clave',
                    semanticsLabel:
                        '${ready ? 'Cambiar' : 'Poner'} clave de $company',
                  ),
                ),
                if (ready)
                  ConfirmButton(
                    removes: true,
                    label: 'Quitar clave',
                    message:
                        '$title deja de responder hasta que pongas otra clave. '
                        'Si alguien más la vio, bórrala también en la página '
                        'de $company.',
                    confirmLabel: 'Sí, quitarla',
                    onConfirm: () => changeAssistant(
                      context,
                      (assistant) => assistant.removeKey(model),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
