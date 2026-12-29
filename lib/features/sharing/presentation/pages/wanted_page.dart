import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/store.dart';
import '../category_icons.dart';
import '../providers/store_providers.dart';

/// Anyone may read it, even without an account.
class WantedPage extends ConsumerWidget {
  const WantedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: 'Qué se necesita hoy',
    description:
        'Lo que recibimos lo entregamos a personas de la iglesia y a '
        'instituciones públicas que lo reparten.',
    onRefresh: () async => ref.invalidate(wantedProvider),
    children: [
      AsyncSection<Wanted>(
        value: ref.watch(wantedProvider),
        empty: 'Por ahora la iglesia no pide nada en especial.',
        onRetry: () => ref.invalidate(wantedProvider),
        builder: (wanted) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final level in Level.values)
              if (wanted.any((each) => each.level == level)) ...[
                SectionTitle(level.label),
                Panel(
                  children: [
                    for (final each in wanted)
                      if (each.level == level)
                        ListTile(
                          leading: CircleAvatar(
                            child: Icon(iconOf(each.category), size: 20),
                          ),
                          title: Text(each.category.label),
                          subtitle: switch (each.note) {
                            null => null,
                            final note => Text(note),
                          },
                        ),
                  ],
                ),
                const SizedBox(height: 28),
              ],
          ],
        ),
      ),
      const SizedBox(height: 8),
      const SectionTitle('Cómo ayudar'),
      const Text(
        'Lleva tu donación a la iglesia. No necesitas tener cuenta. No '
        'recibimos dinero, alcohol, comida abierta ni nada vencido.',
      ),
    ],
  );
}
