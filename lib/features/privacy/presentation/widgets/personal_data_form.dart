import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/date_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../../../nearby/presentation/providers/nearby_providers.dart';
import '../../../territory/presentation/widgets/area_field.dart';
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
  late final _address = TextEditingController(text: widget.saved?.address);
  late final _about = TextEditingController(text: widget.saved?.about);
  late DateTime? _birthDate = widget.saved?.birthDate;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_phone, _place, _address, _about]) {
      controller.dispose();
    }
    super.dispose();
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
              address: _address.text,
              about: _about.text,
              birthDate: _birthDate,
            ),
          );
      // The birth date decides who takes part in a family and in the map.
      container
        ..invalidate(ownDataProvider)
        ..invalidate(familyProvider)
        ..invalidate(ownNearbyProvider)
        ..invalidate(neighboursProvider);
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
      AreaField(
        controller: _place,
        help:
            'Elígelo de la lista si aparece. Solo el barrio, sin la dirección.',
      ),
      LabeledField(
        label: 'Dirección',
        controller: _address,
        maxLength: 160,
        autofillHints: const [AutofillHints.fullStreetAddress],
        help:
            'Solo para que la iglesia pueda visitarte. La comunidad nunca la '
            've.',
      ),
      DateField(
        label: 'Fecha de nacimiento',
        value: _birthDate,
        onChanged: (day) => setState(() => _birthDate = day),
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
        runSpacing: 4,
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
