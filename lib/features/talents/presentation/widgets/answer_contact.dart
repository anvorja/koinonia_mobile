import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/contact.dart';
import '../providers/talents_providers.dart';

/// Saying no is as easy as saying yes, and neither needs an explanation.
class AnswerContact extends ConsumerStatefulWidget {
  const AnswerContact({super.key, required this.contact});

  final Contact contact;

  @override
  ConsumerState<AnswerContact> createState() => _AnswerContactState();
}

class _AnswerContactState extends ConsumerState<AnswerContact> with Attempt {
  final _text = TextEditingController();
  bool? _accepted;
  bool _sharePhone = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _choose(bool? accepted) => setState(() {
    _accepted = accepted;
    error = null;
  });

  Future<void> _send(bool accepted) async {
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => ref
          .read(talentsRepositoryProvider)
          .answer(
            widget.contact.id,
            accepted: accepted,
            text: _text.text,
            sharePhone: accepted && _sharePhone,
          ),
    );
    if (!done) return;
    container
      ..invalidate(contactsProvider)
      ..invalidate(waitingContactsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final accepted = _accepted;
    if (accepted == null) {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton(
            onPressed: () => _choose(true),
            child: Text(
              'Aceptar',
              semanticsLabel: 'Aceptar a ${widget.contact.name}',
            ),
          ),
          OutlinedButton(
            onPressed: () => _choose(false),
            child: Text(
              'No aceptar',
              semanticsLabel: 'No aceptar a ${widget.contact.name}',
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledField(
          label: 'Respuesta (opcional)',
          controller: _text,
          maxLength: 500,
          maxLines: 6,
          help: accepted
              ? 'Dile cómo prefieres que hablen.'
              : 'Puedes dejarla vacía: verá que no aceptaste.',
        ),
        if (accepted)
          CheckField(
            label: 'Compartir mi teléfono',
            help:
                'Solo lo verá ${widget.contact.name}. Puedes retirarlo '
                'después.',
            value: _sharePhone,
            onChanged: (checked) => setState(() => _sharePhone = checked),
          ),
        if (error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: busy ? null : () => _send(accepted),
              child: Text(
                busy
                    ? 'Enviando…'
                    : accepted
                    ? 'Aceptar contacto'
                    : 'Responder que no',
              ),
            ),
            OutlinedButton(
              onPressed: () => _choose(null),
              child: const Text('Volver'),
            ),
          ],
        ),
      ],
    );
  }
}
