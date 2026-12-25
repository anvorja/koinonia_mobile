import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/declaration.dart';
import '../providers/declaration_providers.dart';

class DeclarationForm extends ConsumerStatefulWidget {
  const DeclarationForm({
    super.key,
    required this.sent,
    required this.onSent,
    this.onCancel,
  });

  final Declaration? sent;
  final VoidCallback onSent;
  final VoidCallback? onCancel;

  @override
  ConsumerState<DeclarationForm> createState() => _DeclarationFormState();
}

// Kept alive so that scrolling the page does not lose what is being written.
class _DeclarationFormState extends ConsumerState<DeclarationForm>
    with AutomaticKeepAliveClientMixin {
  late final Declaration _start = widget.sent ?? const Declaration();
  late final _name = TextEditingController(text: _start.legalName);
  late final _phone = TextEditingController(text: _start.phone);
  late final _reference = TextEditingController(text: _start.reference);
  late DateTime? _birthDate = _start.birthDate;
  late DateTime? _attendingSince = _start.attendingSince;
  late Relation _relation = _start.relation;
  late DeclaredBaptism _baptism = _start.baptism;
  bool _busy = false;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final controller in [_name, _phone, _reference]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(declarationRepositoryProvider)
          .send(
            Declaration(
              legalName: _name.text,
              birthDate: _birthDate,
              relation: _relation,
              attendingSince: _attendingSince,
              baptism: _baptism,
              phone: _phone.text,
              reference: _reference.text,
            ),
          );
      // Waits for the new state, so the page never shows the old one.
      container.invalidate(ownDeclarationProvider);
      await container.read(ownDeclarationProvider.future);
      if (mounted) widget.onSent();
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Nombre completo',
          controller: _name,
          maxLength: 120,
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          help: 'Como aparece en tu documento.',
        ),
        DateField(
          label: 'Fecha de nacimiento',
          value: _birthDate,
          onChanged: (day) => setState(() => _birthDate = day),
        ),
        _Options(
          label: 'Tu relación con la iglesia',
          options: [for (final item in Relation.values) (item, item.label)],
          value: _relation,
          onChanged: (value) => setState(() => _relation = value),
        ),
        DateField(
          label: '¿Desde cuándo asistes? (opcional)',
          value: _attendingSince,
          optional: true,
          startYearsAgo: 1,
          onChanged: (day) => setState(() => _attendingSince = day),
          help: 'Si no recuerdas el día, pon uno aproximado.',
        ),
        _Options(
          label: '¿Te bautizaste?',
          options: [
            for (final item in DeclaredBaptism.values) (item, item.label),
          ],
          value: _baptism,
          onChanged: (value) => setState(() => _baptism = value),
        ),
        LabeledField(
          label: 'Teléfono (opcional)',
          controller: _phone,
          maxLength: 25,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          help: 'Solo para aclarar esta solicitud.',
        ),
        LabeledField(
          label: '¿Quién te conoce en la iglesia? (opcional)',
          controller: _reference,
          maxLength: 300,
          maxLines: 6,
          help: 'Por ejemplo, el grupo al que vas o quién te invitó.',
        ),
        if (_error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: _busy ? null : _send,
              child: Text(_busy ? 'Enviando…' : 'Enviar a la iglesia'),
            ),
            if (widget.onCancel case final cancel?)
              OutlinedButton(
                onPressed: _busy ? null : cancel,
                child: const Text('Volver'),
              ),
          ],
        ),
      ],
    );
  }
}

/// Few answers, all of them visible.
class _Options<T> extends StatelessWidget {
  const _Options({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          RadioGroup<T>(
            groupValue: value,
            onChanged: (chosen) {
              if (chosen != null) onChanged(chosen);
            },
            child: Panel(
              children: [
                for (final (option, text) in options)
                  RadioListTile<T>(
                    value: option,
                    title: Text(text, style: theme.textTheme.bodyLarge),
                    controlAffinity: ListTileControlAffinity.trailing,
                    contentPadding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
