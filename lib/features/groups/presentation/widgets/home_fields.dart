import 'package:flutter/material.dart';

import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/group.dart';

/// Where the group meets. Only what belongs to the chosen option is sent.
class HomeChoice extends ChangeNotifier {
  final place = TextEditingController();
  final hostCode = TextEditingController();
  bool own = true;

  void choose({required bool own}) {
    this.own = own;
    notifyListeners();
  }

  String? get problem {
    final written = own ? place : hostCode;
    if (written.text.trim().isNotEmpty) return null;
    return own ? 'Escribe tu dirección.' : 'Escribe el código de esa persona.';
  }

  GroupHome get home =>
      own ? GroupHome.own(place.text) : GroupHome.of(hostCode.text);

  @override
  void dispose() {
    place.dispose();
    hostCode.dispose();
    super.dispose();
  }
}

class HomeFields extends StatelessWidget {
  const HomeFields(this.choice, {super.key});

  final HomeChoice choice;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: choice,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('¿Dónde se reúnen?'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (label, own) in const [
              ('En mi casa', true),
              ('En casa de otra persona', false),
            ])
              ChoiceChip(
                label: Text(label),
                selected: choice.own == own,
                onSelected: (_) => choice.choose(own: own),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (choice.own)
          LabeledField(
            key: const ValueKey('place'),
            label: 'Tu dirección',
            controller: choice.place,
            maxLength: 200,
            autofillHints: const [AutofillHints.fullStreetAddress],
            help:
                'La ven el pastor que aprueba el grupo y quienes entren. Los '
                'demás solo ven el barrio.',
          )
        else
          LabeledField(
            key: const ValueKey('code'),
            label: 'Código de esa persona',
            controller: choice.hostCode,
            maxLength: 8,
            autocorrect: false,
            capitalization: TextCapitalization.characters,
            help:
                'Está en su «Perfil». Le preguntaremos si quiere, y ella '
                'escribe su dirección.',
          ),
      ],
    ),
  );
}
