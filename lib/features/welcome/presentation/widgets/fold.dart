import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// A title that opens to show its text.
class Fold extends StatelessWidget {
  const Fold({
    super.key,
    required this.title,
    required this.summary,
    required this.text,
  });

  final String title;
  final String summary;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: AppTheme.rowPadding,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: Text(
        summary,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      children: [
        Text(text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.6)),
      ],
    );
  }
}
