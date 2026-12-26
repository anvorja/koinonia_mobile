import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../privacy/domain/entities/community_person.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../../../talents/presentation/providers/talents_providers.dart';
import '../providers/safety_providers.dart';

/// Reports or blocks a person. Blocking explains itself before doing it.
class PersonActions extends ConsumerStatefulWidget {
  const PersonActions({super.key, required this.person});

  final CommunityPerson person;

  @override
  ConsumerState<PersonActions> createState() => _PersonActionsState();
}

class _PersonActionsState extends ConsumerState<PersonActions> {
  bool _asking = false;
  bool _busy = false;
  String? _error;

  Future<void> _block() async {
    if (_busy) return;
    final person = widget.person;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(safetyRepositoryProvider).block(person.accountId);
      container
        ..invalidate(blockedProvider)
        ..invalidate(contactsProvider)
        ..invalidate(waitingContactsProvider)
        ..invalidate(familyProvider)
        ..invalidate(waitingFamilyProvider)
        ..invalidate(talentSearchProvider);
      messenger.showSnackBar(
        SnackBar(content: Text('Bloqueaste a ${person.name}')),
      );
      if (mounted) context.go('/perfil/seguridad');
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final person = widget.person;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_asking) ...[
          Text(
            'No verás el perfil de ${person.name} ni verá el tuyo. No le '
            'avisamos, y puedes desbloquear cuando quieras.',
          ),
          const SizedBox(height: 16),
        ],
        if (_error case final error?) FormError(error),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _asking
              ? [
                  FilledButton(
                    onPressed: _busy ? null : _block,
                    child: Text(_busy ? 'Bloqueando…' : 'Sí, bloquear'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _asking = false;
                      _error = null;
                    }),
                    child: const Text('Volver'),
                  ),
                ]
              : [
                  OutlinedButton(
                    onPressed: () => context.go(
                      '/perfil/seguridad/denunciar?de=${person.accountId}',
                    ),
                    child: const Text('Denunciar'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => _asking = true),
                    child: const Text('Bloquear'),
                  ),
                ],
        ),
      ],
    );
  }
}
