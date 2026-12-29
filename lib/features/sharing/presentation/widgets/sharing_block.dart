import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// One item of a list: its name, where it stands, its facts and what can be
/// done.
class SharingBlock extends StatelessWidget {
  const SharingBlock({
    super.key,
    required this.title,
    this.standing,
    this.facts = const [],
    this.actions = const [],
  });

  final String title;
  final String? standing;

  /// Those that are not known are left out.
  final List<String?> facts;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (standing case final standing?)
            Text(standing, style: theme.textTheme.labelLarge),
          for (final fact in facts)
            if (fact != null) Text(fact),
          ...actions,
        ],
      ),
    );
  }
}

/// The green button of what the page is for.
ButtonStyle goStyle() => FilledButton.styleFrom(
  backgroundColor: AppTheme.go,
  foregroundColor: AppTheme.onGo,
);

/// Sends a form, or leaves it.
class FormButtons extends StatelessWidget {
  const FormButtons({
    super.key,
    required this.label,
    required this.busy,
    required this.onSend,
    required this.onClose,
  });

  final String label;
  final bool busy;

  /// Null while something is missing.
  final VoidCallback? onSend;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 4,
    children: [
      FilledButton(
        style: goStyle(),
        onPressed: busy ? null : onSend,
        child: Text(busy ? 'Enviando…' : label),
      ),
      OutlinedButton(
        onPressed: busy ? null : onClose,
        child: const Text('Volver'),
      ),
    ],
  );
}
