import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/contact.dart';
import '../providers/talents_providers.dart';

/// Optional, and only for the two of them: it never becomes a score.
class ServiceResult extends ConsumerStatefulWidget {
  const ServiceResult({super.key, required this.contact});

  final Contact contact;

  @override
  ConsumerState<ServiceResult> createState() => _ServiceResultState();
}

class _ServiceResultState extends ConsumerState<ServiceResult> with Attempt {
  Future<void> _say(bool done) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final contact = widget.contact;
    await attempt(
      () => ref
          .read(talentsRepositoryProvider)
          // The same one again takes it back.
          .result(contact.id, done: contact.done == done ? null : done),
    );
    container.invalidate(contactsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contact = widget.contact;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        const SizedBox(height: 4),
        Text('¿Se hizo lo que acordaron?', style: theme.textTheme.labelLarge),
        Text(
          [
            'Es opcional y solo lo ven ustedes dos.',
            if (contact.otherDone case final said?)
              '${contact.name} dice que ${said ? 'sí' : 'no'} se hizo.',
          ].join(' '),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (done, text) in const [
              (true, 'Sí se hizo'),
              (false, 'No se hizo'),
            ])
              ChoiceChip(
                label: Text(text),
                selected: contact.done == done,
                onSelected: busy ? null : (_) => _say(done),
              ),
          ],
        ),
        if (error case final error?) FormError(error),
      ],
    );
  }
}
