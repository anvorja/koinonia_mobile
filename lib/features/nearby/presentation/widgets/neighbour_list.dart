import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/nearby.dart';

/// The same as the map, in words and from near to far.
class NeighbourList extends StatelessWidget {
  const NeighbourList({super.key, required this.found, required this.selected});

  final List<Neighbour> found;
  final Place? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = [
      for (final each in found)
        if (selected == null || each.point == selected) each,
    ];
    if (shown.isEmpty) {
      return const Text('Nadie de la lista tiene ese nombre o ese barrio.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final step in {for (final each in shown) each.closeness}) ...[
          if (step != null) ...[
            Semantics(
              header: true,
              child: Text(step.title, style: theme.textTheme.labelLarge),
            ),
            const SizedBox(height: 8),
          ],
          Panel(
            children: [
              for (final each in shown)
                if (each.closeness == step)
                  ListTile(
                    title: Text(each.name, style: theme.textTheme.titleMedium),
                    subtitle: switch (each.neighborhood) {
                      final name? => Text(
                        'Barrio $name',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      null => null,
                    },
                    // Their page is for who takes part in the community.
                    trailing: step == null
                        ? null
                        : const Icon(Icons.chevron_right),
                    onTap: step == null
                        ? null
                        : () => context.push(
                            '/inicio/cerca/personas/${each.accountId}',
                          ),
                  ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}
