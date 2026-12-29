import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../domain/entities/emergency.dart';

/// What an authority said is never mixed with what the church says.
class Bulletins extends StatelessWidget {
  const Bulletins(this.bulletins, {super.key});

  final List<Bulletin> bulletins;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    List<Widget> part(String title, Iterable<Bulletin> some) => [
      if (some.isNotEmpty) Text(title, style: theme.textTheme.titleMedium),
      for (final Bulletin(:text, :source, :link, :at) in some)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            if (source != null) Text(source, style: theme.textTheme.labelLarge),
            Text(text),
            Text('${formatDay(at)}, ${formatTime(at)}', style: quiet),
            if (link != null)
              OutsideButton(
                label: 'Ver en su página',
                link: link,
                failure: 'No pudimos abrir la página.',
              ),
          ],
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        ...part(
          'Lo que dicen las autoridades',
          bulletins.where((each) => each.source != null),
        ),
        ...part(
          'Lo que dice la iglesia',
          bulletins.where((each) => each.source == null),
        ),
      ],
    );
  }
}
