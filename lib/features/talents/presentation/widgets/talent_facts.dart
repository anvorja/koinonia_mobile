import 'package:flutter/material.dart';

import '../../domain/entities/talent.dart';

/// What someone says they can do, and whether the church saw a document.
class TalentFacts extends StatelessWidget {
  const TalentFacts({super.key, required this.talent});

  final Talent talent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final about = talent.about;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(about.title, style: theme.textTheme.titleMedium),
        if (about.description case final text?) Text(text),
        Text(
          '${about.kind.label}. ${about.category.label}. '
          '${about.terms.offer}.',
          style: quiet,
        ),
        if (talent.verified)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Icon(Icons.verified_outlined, color: theme.colorScheme.secondary),
              Expanded(
                child: Text(
                  'Documento revisado por la iglesia',
                  style: theme.textTheme.labelLarge,
                ),
              ),
            ],
          )
        else if (about.kind.provable)
          Text(
            'Lo dice la persona. La iglesia no lo ha comprobado.',
            style: quiet,
          ),
      ],
    );
  }
}
