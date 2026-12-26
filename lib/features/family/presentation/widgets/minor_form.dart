import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/policy_button.dart';
import '../../domain/entities/family.dart';
import '../providers/family_providers.dart';
import 'form_actions.dart';

class MinorForm extends ConsumerStatefulWidget {
  const MinorForm({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  ConsumerState<MinorForm> createState() => _MinorFormState();
}

class _MinorFormState extends ConsumerState<MinorForm> with Attempt {
  final _name = TextEditingController();
  DateTime? _birthDate;
  TieKind? _kind;
  bool _authorized = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final (kind, birthDate) = (_kind, _birthDate);
    if (kind == null || birthDate == null || _name.text.trim().isEmpty) {
      setState(
        () => error = 'Escribe el nombre, la fecha y qué eres del menor.',
      );
      return;
    }
    if (!_authorized) {
      setState(() => error = 'Falta tu autorización.');
      return;
    }
    FocusScope.of(context).unfocus();
    final done = await attempt(() async {
      final policy = await ref.read(policyProvider.future);
      if (!mounted) return;
      await changeFamily(
        context,
        (family) => family.declareMinor(
          MinorDraft(
            kind: kind,
            legalName: _name.text,
            birthDate: birthDate,
            authorized: _authorized,
            policyVersion: policy.version,
          ),
        ),
      );
    });
    if (done) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    // Kept while the form is open: what is authorized is this version.
    ref.watch(policyProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Nombre completo del menor',
          controller: _name,
          maxLength: 120,
          capitalization: TextCapitalization.words,
          help: 'Como está en su documento.',
        ),
        DateField(
          label: 'Fecha de nacimiento',
          value: _birthDate,
          startYearsAgo: 8,
          onChanged: (day) => setState(() {
            _birthDate = day;
            error = null;
          }),
        ),
        ChoiceField<TieKind>(
          label: '¿Qué eres del menor?',
          value: _kind,
          options: TieKind.ofMinor,
          onChanged: (chosen) => setState(() {
            _kind = chosen;
            error = null;
          }),
        ),
        CheckField(
          label:
              'Lo represento legalmente y autorizo que la iglesia use sus '
              'datos',
          help: 'Según la política de datos.',
          value: _authorized,
          onChanged: (checked) => setState(() {
            _authorized = checked;
            error = null;
          }),
        ),
        const PolicyButton(),
        const SizedBox(height: 16),
        FormActions(
          label: 'Enviar a la iglesia',
          busy: busy,
          error: error,
          onSend: _send,
          onClose: widget.onClose,
        ),
      ],
    );
  }
}
