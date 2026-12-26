import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../../../talents/presentation/providers/talents_providers.dart';
import '../../domain/entities/safety_report.dart';
import '../providers/safety_providers.dart';

class BlockedTile extends ConsumerStatefulWidget {
  const BlockedTile({super.key, required this.person});

  final BlockedPerson person;

  @override
  ConsumerState<BlockedTile> createState() => _BlockedTileState();
}

class _BlockedTileState extends ConsumerState<BlockedTile> {
  bool _busy = false;

  Future<void> _unblock() async {
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _busy = true);
    try {
      final id = widget.person.accountId;
      await ref.read(safetyRepositoryProvider).unblock(id);
      container
        ..invalidate(blockedProvider)
        ..invalidate(communityPersonProvider(id))
        ..invalidate(contactsProvider)
        ..invalidate(waitingContactsProvider)
        ..invalidate(familyProvider)
        ..invalidate(waitingFamilyProvider)
        ..invalidate(talentSearchProvider);
    } on AppFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Text(
          widget.person.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        OutlinedButton(
          onPressed: _busy ? null : _unblock,
          child: Text(
            _busy ? 'Desbloqueando…' : 'Desbloquear',
            semanticsLabel: 'Desbloquear a ${widget.person.name}',
          ),
        ),
      ],
    ),
  );
}
