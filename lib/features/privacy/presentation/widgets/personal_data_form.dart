import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/own_data.dart';
import '../providers/privacy_providers.dart';

class PersonalDataForm extends ConsumerStatefulWidget {
  const PersonalDataForm({
    super.key,
    required this.saved,
    required this.onSaved,
    this.onCancel,
  });

  final PersonalData? saved;

  /// Receives the data as the server kept them.
  final ValueChanged<PersonalData?> onSaved;
  final VoidCallback? onCancel;

  @override
  ConsumerState<PersonalDataForm> createState() => _PersonalDataFormState();
}

class _PersonalDataFormState extends ConsumerState<PersonalDataForm> {
  late final _phone = TextEditingController(text: widget.saved?.phone);
  late final _place = TextEditingController(text: widget.saved?.neighborhood);
  late final _about = TextEditingController(text: widget.saved?.about);
  late DateTime? _birthDate = widget.saved?.birthDate;
  late final _birthText = TextEditingController(text: _birthLabel);
  bool _busy = false;
  String? _error;

  String get _birthLabel => switch (_birthDate) {
    final day? => formatDate(day),
    null => '',
  };

  @override
  void dispose() {
    for (final controller in [_phone, _place, _about, _birthText]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseBirthDate() async {
    final today = DateTime.now();
    final chosen = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(today.year - 30),
      firstDate: DateTime(today.year - 119),
      lastDate: today,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Fecha de nacimiento',
    );
    if (chosen == null || !mounted) return;
    setState(() => _birthDate = chosen);
    _birthText.text = _birthLabel;
  }

  Future<void> _save() async {
    if (_busy) return;
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final kept = await ref
          .read(privacyRepositoryProvider)
          .save(
            PersonalData(
              phone: _phone.text,
              neighborhood: _place.text,
              about: _about.text,
              birthDate: _birthDate,
            ),
          );
      container.invalidate(ownDataProvider);
      if (mounted) widget.onSaved(kept);
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LabeledField(
        label: 'Teléfono',
        controller: _phone,
        maxLength: 25,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        help: 'Nunca se muestra a la comunidad.',
      ),
      LabeledField(
        label: 'Barrio',
        controller: _place,
        maxLength: 80,
        capitalization: TextCapitalization.words,
        help: 'Solo el barrio, sin la dirección.',
      ),
      LabeledField(
        label: 'Fecha de nacimiento',
        controller: _birthText,
        onTap: _chooseBirthDate,
        help:
            'Sirve para confirmar que eres mayor de edad. Nunca se muestra a la '
            'comunidad.',
      ),
      LabeledField(
        label: 'Sobre ti',
        controller: _about,
        maxLength: 300,
        maxLines: 6,
        help:
            'Una presentación corta. No pongas aquí teléfonos ni direcciones.',
      ),
      if (_error case final error?) FormError(error),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Guardando…' : 'Guardar mis datos'),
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
