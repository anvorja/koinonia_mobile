import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../providers/manual_providers.dart';

/// As small as the data policy: both are long texts to consult.
class ManualPage extends ConsumerWidget {
  const ManualPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final small = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(fontSize: 13, height: 1.5);
    final strong = small?.copyWith(fontWeight: FontWeight.w600);
    return SubPage(
      title: 'Manual de usuario',
      description:
          'Lo que puedes hacer con tu cuenta. Abre el tema que '
          'necesites.',
      children: [
        AsyncSection(
          value: ref.watch(manualProvider),
          empty: 'El manual no está disponible.',
          onRetry: () => ref.invalidate(manualProvider),
          builder: (chapters) => Panel(
            children: [
              for (final chapter in chapters)
                ExpansionTile(
                  title: Text(
                    chapter.title,
                    style: strong?.copyWith(fontSize: 14),
                  ),
                  // The panel already draws the lines.
                  shape: const Border(),
                  tilePadding: AppTheme.rowPadding,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final topic in chapter.topics) ...[
                      Semantics(
                        header: true,
                        child: Text(topic.title, style: strong),
                      ),
                      const SizedBox(height: 4),
                      Text(topic.text, style: small),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
