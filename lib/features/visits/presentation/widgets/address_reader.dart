import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/visit.dart';
import '../providers/visits_providers.dart';

/// Each reading is recorded, so it happens only when asked for. The address is
/// not kept anywhere.
class AddressReader extends ConsumerStatefulWidget {
  const AddressReader({super.key, required this.visitId});

  final String visitId;

  @override
  ConsumerState<AddressReader> createState() => _AddressReaderState();
}

class _AddressReaderState extends ConsumerState<AddressReader> with Attempt {
  HomeAddress? _read;

  Future<void> _open() => attempt(
    () async => _read = await ref
        .read(visitsRepositoryProvider)
        .address(widget.visitId),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final read = _read;
    if (read == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          OutlinedButton(
            onPressed: busy ? null : _open,
            child: Text(busy ? 'Abriendo…' : 'Ver la dirección'),
          ),
          if (error case final error?) FormError(error),
        ],
      );
    }
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            read.address ?? 'Ya no tiene una dirección escrita.',
            style: theme.textTheme.titleMedium,
          ),
          if (read.phone case final phone?)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(phone, style: theme.textTheme.titleMedium),
                OutlinedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(ClipboardData(text: phone));
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Copiaste el número')),
                    );
                  },
                  child: const Text('Copiar número'),
                ),
              ],
            )
          else
            Text(
              'No ha autorizado que la llamen por teléfono.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
