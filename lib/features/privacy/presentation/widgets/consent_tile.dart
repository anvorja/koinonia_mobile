import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../../../nearby/presentation/providers/nearby_providers.dart';
import '../../../talents/presentation/providers/talents_providers.dart';
import '../../../verification/presentation/providers/declaration_providers.dart';
import '../../../visits/presentation/providers/visits_providers.dart';
import '../../domain/entities/privacy.dart';
import '../providers/privacy_providers.dart';

/// One permission. It is off until the person turns it on.
class ConsentTile extends ConsumerStatefulWidget {
  const ConsentTile({super.key, required this.privacy, required this.choice});

  final Privacy privacy;
  final Choice choice;

  @override
  ConsumerState<ConsentTile> createState() => _ConsentTileState();
}

class _ConsentTileState extends ConsumerState<ConsentTile> {
  bool _busy = false;
  String? _error;

  Future<void> _change(bool granted) async {
    if (_busy) return;
    // This one also deletes data, so it asks first.
    if (!granted &&
        widget.choice.purpose == Purpose.personalData &&
        await _confirm() != true) {
      return;
    }
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(privacyRepositoryProvider)
          .decide(
            widget.choice.purpose,
            granted: granted,
            policyVersion: widget.privacy.policyVersion,
          );
    } on AppFailure catch (failure) {
      _error = failure.message;
    } finally {
      container
        ..invalidate(privacyProvider)
        ..invalidate(ownDataProvider)
        ..invalidate(ownDeclarationProvider)
        ..invalidate(ownTalentsProvider)
        ..invalidate(contactsProvider)
        ..invalidate(waitingContactsProvider)
        ..invalidate(familyProvider)
        ..invalidate(waitingFamilyProvider)
        ..invalidate(ownNearbyProvider)
        ..invalidate(neighboursProvider)
        ..invalidate(ownVisitProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirm() => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('¿Borrar lo que escribiste?'),
      content: const Text(
        'Borraremos el teléfono, el barrio, la dirección, la fecha de '
        'nacimiento y la presentación, tus talentos, tus contactos, tu familia '
        'y tu hogar, tu punto en el mapa, y tu solicitud de verificación si '
        'espera respuesta. Se apagarán los demás permisos. Los datos oficiales '
        'de la iglesia no cambian.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Borrar y desactivar'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final choice = widget.choice;
    final missing = widget.privacy.missingFor(choice);
    final note = missing != null
        ? 'Primero activa «${missing.title}».'
        : choice.needsRenewal
        ? 'La política cambió. Léela y, si estás de acuerdo, actívalo de nuevo.'
        : null;
    final canChange =
        choice.given ||
        (missing == null && widget.privacy.policyVersion != null);
    return SwitchListTile(
      value: choice.given,
      onChanged: canChange && !_busy ? _change : null,
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      title: Text(
        choice.purpose.title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            choice.purpose.text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(note, style: theme.textTheme.bodyMedium),
          ],
          if (_error case final error?) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
