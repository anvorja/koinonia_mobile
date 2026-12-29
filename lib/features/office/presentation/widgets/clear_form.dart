import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../volunteers/domain/entities/volunteering.dart';
import '../providers/office_providers.dart';

/// Lets someone do one kind of delicate task. Without [code] it is written.
class ClearForm extends StatefulWidget {
  const ClearForm({
    super.key,
    required this.label,
    this.code,
    this.risk,
    this.basis,
  });

  /// Of the button that opens it.
  final String label;
  final String? code;
  final Risk? risk;
  final String? basis;

  @override
  State<ClearForm> createState() => _ClearFormState();
}

class _ClearFormState extends State<ClearForm>
    with AutomaticKeepAliveClientMixin, Attempt {
  final _code = TextEditingController();
  late final _basis = TextEditingController(text: widget.basis);
  late Risk? _risk = widget.risk;
  DateTime? _until;
  bool _open = false;

  @override
  bool get wantKeepAlive => _open;

  @override
  void dispose() {
    _code.dispose();
    _basis.dispose();
    super.dispose();
  }

  void _close() {
    setState(() {
      _open = false;
      error = null;
    });
    updateKeepAlive();
  }

  Future<void> _send() async {
    final (risk, until) = (_risk, _until);
    if (risk == null || until == null) {
      setState(
        () => error = risk == null
            ? 'Elige la tarea delicada.'
            : 'Elige el último día de la autorización.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeOffice(
        context,
        (office) => office.clearVolunteer(
          widget.code ?? _code.text.trim(),
          risk,
          _basis.text,
          until,
        ),
      ),
    );
    if (done && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (!_open) {
      return OutlinedButton(
        onPressed: () {
          setState(() => _open = true);
          updateKeepAlive();
        },
        child: Text(widget.label),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.code == null) ...[
          LabeledField(
            label: 'Código de la persona',
            controller: _code,
            maxLength: 8,
            autocorrect: false,
            capitalization: TextCapitalization.characters,
            help: 'Está en su «Perfil».',
          ),
          ChoiceField<Risk>(
            label: 'Tarea delicada',
            value: _risk,
            hint: 'Elige una',
            options: {
              for (final each in Risk.values)
                if (each != Risk.none) each: each.label,
            },
            onChanged: (risk) => setState(() {
              _risk = risk;
              error = null;
            }),
          ),
        ],
        LabeledField(
          label: 'Qué revisaste',
          controller: _basis,
          maxLength: 300,
          maxLines: 5,
          help:
              'Por ejemplo, entrevista y referencias. La persona lo puede '
              'leer. No escribas datos de salud ni antecedentes.',
        ),
        DateField(
          label: 'Último día de la autorización',
          value: _until,
          daysAhead: 730,
          help: 'Máximo dos años. Después la revisas otra vez.',
          onChanged: (day) => setState(() {
            _until = day;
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
              child: Text(busy ? 'Guardando…' : 'Autorizar'),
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
