import 'package:flutter/material.dart';

import '../../../../core/widgets/page_body.dart';

/// One answer among a few, all of them in sight.
class ChoicePanel<T extends Object> extends StatelessWidget {
  const ChoicePanel({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
    this.help,
  });

  final String title;
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(title, style: theme.textTheme.labelLarge),
          RadioGroup<T>(
            groupValue: value,
            onChanged: (chosen) {
              if (chosen != null) onChanged(chosen);
            },
            child: Panel(
              children: [
                for (final MapEntry(:key, value: label) in options.entries)
                  RadioListTile<T>(
                    value: key,
                    title: Text(label, style: theme.textTheme.bodyLarge),
                    controlAffinity: ListTileControlAffinity.trailing,
                    contentPadding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
                  ),
              ],
            ),
          ),
          if (help case final text?)
            Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
