import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// The church is not an emergency service, and says so before anything else.
class EmergencyLines extends StatelessWidget {
  const EmergencyLines({super.key});

  static const _lines = [
    ('123', 'Emergencias'),
    ('141', 'ICBF, para proteger a un menor de edad'),
    ('155', 'Orientación por violencia contra las mujeres'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;
    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: AppTheme.panelShape,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Si alguien está en peligro ahora, llama primero',
              style: theme.textTheme.titleMedium?.copyWith(color: color),
            ),
          ),
          for (final (number, label) in _lines)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$number  ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: label),
                ],
              ),
              style: theme.textTheme.bodyLarge?.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}
