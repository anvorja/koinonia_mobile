import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../providers/welcome_providers.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return PageBody(
      title: 'Primeros Pasos',
      description:
          'Conoce la iglesia a tu ritmo. No necesitas una cuenta para leer '
          'esto.',
      children: [
        AsyncSection(
          value: ref.watch(welcomeContentsProvider),
          empty: 'Estamos preparando esta sección.',
          onRetry: () => ref.invalidate(welcomeContentsProvider),
          builder: (contents) => Panel(
            children: [
              for (final content in contents)
                ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  title: Text(
                    content.title,
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    content.summary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  children: [
                    Text(
                      content.body,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
