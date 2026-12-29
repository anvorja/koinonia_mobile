import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../providers/learning_providers.dart';

/// Closed at first: each time it opens is recorded.
class GuestList extends StatefulWidget {
  const GuestList({super.key, required this.workshopId, this.byOffice = false});

  final String workshopId;
  final bool byOffice;

  @override
  State<GuestList> createState() => _GuestListState();
}

class _GuestListState extends State<GuestList> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      OutlinedButton(
        onPressed: () => setState(() => _open = !_open),
        child: Text(_open ? 'Ocultar inscritos' : 'Ver inscritos'),
      ),
      if (_open) _Guests((id: widget.workshopId, byOffice: widget.byOffice)),
    ],
  );
}

class _Guests extends ConsumerWidget {
  const _Guests(this.workshop);

  final ({String id, bool byOffice}) workshop;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncSection(
    value: ref.watch(guestsProvider(workshop)),
    empty: 'Todavía no hay inscritos.',
    onRetry: () => ref.invalidate(guestsProvider(workshop)),
    builder: (guests) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final each in guests) Text(each.label),
        const Text('Queda registro de quién abre esta lista. No la compartas.'),
      ],
    ),
  );
}
