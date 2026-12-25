import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/theme_preference.dart';
import '../controllers/theme_controller.dart';

class AppearanceSetting extends ConsumerWidget {
  const AppearanceSetting({super.key});

  static const _options = [
    (
      ThemePreference.system,
      'Usar tema del dispositivo',
      Icons.phone_android_outlined,
    ),
    (ThemePreference.light, 'Claro', Icons.light_mode_outlined),
    (ThemePreference.dark, 'Oscuro', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Apariencia', style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: 8),
        Text(
          'Se guarda solo en este dispositivo. En los demás puedes elegir otra.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        RadioGroup<ThemePreference>(
          groupValue: ref.watch(themeControllerProvider),
          onChanged: (value) {
            if (value != null) {
              ref.read(themeControllerProvider.notifier).select(value);
            }
          },
          child: Panel(
            children: [
              for (final (value, label, icon) in _options)
                RadioListTile<ThemePreference>(
                  value: value,
                  title: Text(label, style: theme.textTheme.bodyLarge),
                  secondary: Icon(icon),
                  controlAffinity: ListTileControlAffinity.trailing,
                  contentPadding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
