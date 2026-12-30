import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/hymnal.dart';
import '../providers/hymnal_providers.dart';

/// So it can be sung where there is no connection.
class KeepHymnal extends ConsumerWidget {
  const KeepHymnal(this.hymnal, {super.key});

  final Hymnal hymnal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keeping = ref.watch(keepingProvider).value;
    if (keeping == null) return const SizedBox.shrink();
    if (keeping.busy) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text('Guardando: ${keeping.saved} de ${hymnal.pages} páginas'),
          LinearProgressIndicator(
            value: keeping.saved / hymnal.pages,
            semanticsLabel: 'Guardando el himnario',
          ),
          const Text('Puedes seguir usando Koinonía mientras tanto.'),
        ],
      );
    }
    if (keeping.saved >= hymnal.pages) {
      return const Text(
        'El himnario está guardado en este celular. Puedes leerlo sin '
        'internet.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        const Text(
          'Guárdalo para leerlo sin internet. Ocupa unos 50 MB: hazlo con '
          'wifi.',
        ),
        if (keeping.error case final error?) FormError(error),
        OutlinedButton(
          onPressed: ref.read(keepingProvider.notifier).keepAll,
          child: const Text('Guardar en este celular'),
        ),
      ],
    );
  }
}
