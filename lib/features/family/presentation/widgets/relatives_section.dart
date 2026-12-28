import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/family.dart';
import '../providers/family_providers.dart';
import 'family_section.dart';
import 'form_actions.dart';
import 'yes_or_no.dart';

class RelativesSection extends StatelessWidget {
  const RelativesSection({super.key, required this.family});

  final Family family;

  @override
  Widget build(BuildContext context) => FamilySection(
    title: 'Parentesco',
    text:
        'Cuenta cuando los dos lo confirman. Cada uno ve el nombre del otro y '
        'nada más.',
    addLabel: family.ready ? 'Agregar familiar' : null,
    form: (close) => _RelativeForm(onClose: close),
    children: [
      FamilyPanel(
        children: [
          for (final relative in family.relatives)
            _RelativeTile(key: ValueKey(relative.id), relative: relative),
        ],
      ),
    ],
  );
}

class _RelativeTile extends StatelessWidget {
  const _RelativeTile({super.key, required this.relative});

  final Relative relative;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Relative(:id, :name, :kind, :confirmed, :waitsForMe) = relative;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(name, style: theme.textTheme.titleMedium),
          Text(
            waitsForMe ? 'Dice que para ti es: ${kind.label}' : kind.label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (!confirmed && !waitsForMe) const Text('Esperas su respuesta'),
          const SizedBox(height: 6),
          if (waitsForMe)
            YesOrNo(
              yes: 'Confirmar',
              about: name,
              onAnswer: (accepted) => changeFamily(
                context,
                (family) => family.answerRelative(id, accepted: accepted),
              ),
            )
          else
            ConfirmButton(
              removes: true,
              label: confirmed ? 'Quitar' : 'Cancelar solicitud',
              message: confirmed
                  ? 'Tú y $name dejarán de aparecer como familiares. Para '
                        'volver, uno lo pide y el otro confirma.'
                  : '$name ya no podrá confirmarlo.',
              confirmLabel: confirmed ? 'Sí, quitar' : 'Sí, cancelar',
              onConfirm: () =>
                  changeFamily(context, (family) => family.endRelative(id)),
            ),
        ],
      ),
    );
  }
}

class _RelativeForm extends StatefulWidget {
  const _RelativeForm({required this.onClose});

  final VoidCallback onClose;

  @override
  State<_RelativeForm> createState() => _RelativeFormState();
}

class _RelativeFormState extends State<_RelativeForm> with Attempt {
  final _code = TextEditingController();
  TieKind? _kind;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final kind = _kind;
    if (kind == null || _code.text.trim().isEmpty) {
      setState(() => error = 'Escribe el código y elige qué es de ti.');
      return;
    }
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeFamily(
        context,
        (family) => family.propose(_code.text.trim(), kind),
      ),
    );
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Código de su cuenta',
        controller: _code,
        maxLength: 20,
        capitalization: TextCapitalization.characters,
        help: 'Está en su perfil. Pídeselo.',
      ),
      ChoiceField<TieKind>(
        label: '¿Qué es de ti?',
        value: _kind,
        options: {for (final each in TieKind.values) each: each.label},
        onChanged: (chosen) => setState(() {
          _kind = chosen;
          error = null;
        }),
      ),
      FormActions(
        label: 'Pedir que confirme',
        busy: busy,
        error: error,
        onSend: _send,
        onClose: widget.onClose,
      ),
    ],
  );
}
