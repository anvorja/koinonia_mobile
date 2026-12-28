import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../providers/groups_providers.dart';
import 'form_buttons.dart';

/// Nobody else can say yes for the person who lives there.
class HostAnswer extends ConsumerStatefulWidget {
  const HostAnswer(this.id, {super.key});

  final String id;

  @override
  ConsumerState<HostAnswer> createState() => _HostAnswerState();
}

class _HostAnswerState extends ConsumerState<HostAnswer> with Attempt {
  final _place = TextEditingController();

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Future<void> _answer({required bool accepted}) async {
    if (accepted && _place.text.trim().isEmpty) {
      setState(() => error = 'Escribe tu dirección para recibirlo.');
      return;
    }
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(groupsRepositoryProvider);
    FocusScope.of(context).unfocus();
    await attempt(
      () => changeGroups(
        container,
        () => accepted
            ? repository.host(widget.id, _place.text)
            : repository.stopHosting(widget.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.symmetric(vertical: 4),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: AppTheme.panelShape,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Te preguntan si este grupo se puede reunir en tu casa. Es tu '
          'decisión, y puedes cambiarla cuando quieras.',
        ),
        const SizedBox(height: 16),
        LabeledField(
          label: 'Tu dirección',
          controller: _place,
          maxLength: 200,
          autofillHints: const [AutofillHints.fullStreetAddress],
          help:
              'La ven el pastor que aprueba el grupo, su líder y quienes '
              'entren.',
        ),
        if (error case final error?) FormError(error),
        FormButtons(
          label: 'Sí, recibirlo en mi casa',
          busy: busy,
          onSend: () => _answer(accepted: true),
          back: 'No puedo',
          onBack: () => _answer(accepted: false),
        ),
      ],
    ),
  );
}
