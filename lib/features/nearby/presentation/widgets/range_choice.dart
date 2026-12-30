import 'package:flutter/material.dart';

import '../../domain/entities/nearby.dart';

/// How far to look.
class RangeChoice extends StatelessWidget {
  const RangeChoice({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = _own,
  });

  static String _own(Closeness each) => each.label;

  final Closeness value;
  final ValueChanged<Closeness> onChanged;
  final String Function(Closeness each) label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hasta qué distancia', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            for (final each in Closeness.values)
              ChoiceChip(
                label: Text(label(each)),
                selected: each == value,
                showCheckmark: false,
                side: BorderSide(
                  color: each == value ? colors.primary : colors.outline,
                ),
                backgroundColor: colors.surface,
                selectedColor: colors.primary,
                labelStyle: theme.textTheme.labelMedium?.copyWith(
                  color: each == value ? colors.onPrimary : colors.onSurface,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                onSelected: (_) => onChanged(each),
              ),
          ],
        ),
      ],
    );
  }
}
