import 'package:flutter/material.dart';

/// A yes or no, with what it means below.
class CheckField extends StatelessWidget {
  const CheckField({
    super.key,
    required this.label,
    this.help,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? help;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: help == null ? 0 : 16),
      child: Material(
        type: MaterialType.transparency,
        child: CheckboxListTile(
          value: value,
          onChanged: (checked) => onChanged(checked ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: theme.textTheme.labelLarge),
          subtitle: switch (help) {
            final help? => Text(
              help,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            null => null,
          },
        ),
      ),
    );
  }
}
