import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../domain/entities/talent.dart';
import '../providers/talents_providers.dart';
import 'talent_form.dart';

class OwnTalentTile extends ConsumerStatefulWidget {
  const OwnTalentTile({super.key, required this.talent});

  final OwnTalent talent;

  @override
  ConsumerState<OwnTalentTile> createState() => _OwnTalentTileState();
}

class _OwnTalentTileState extends ConsumerState<OwnTalentTile> {
  bool _editing = false;

  Future<void> _then(Future<void> Function(String id) action) async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await action(widget.talent.id);
    } finally {
      // Also after a failure: the list may be out of date.
      container.invalidate(ownTalentsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final talent = widget.talent;
    final about = talent.about;
    final repository = ref.watch(talentsRepositoryProvider);
    return Padding(
      padding: AppTheme.blockPadding,
      child: _editing
          ? TalentForm(
              talent: talent,
              onClose: () => setState(() => _editing = false),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(about.title, style: theme.textTheme.titleMedium),
                if (about.description case final text?) Text(text),
                Text(
                  '${about.kind.label}. ${about.category.label}. '
                  '${about.terms.label}.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (talent.reviewText case final text?)
                  Text(text, style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    OutlinedButton(
                      onPressed: () => setState(() => _editing = true),
                      child: Text(
                        'Cambiar',
                        semanticsLabel: 'Cambiar ${about.title}',
                      ),
                    ),
                    if (talent.canAskReview)
                      ConfirmButton(
                        label: 'Pedir comprobación',
                        message:
                            'La iglesia revisará el documento que lo '
                            'demuestra, como un diploma o una tarjeta '
                            'profesional. Llévalo a la secretaría. No '
                            'guardamos copia.',
                        confirmLabel: 'Pedirla',
                        onConfirm: () => _then(repository.askReview),
                      ),
                    ConfirmButton(
                      removes: true,
                      label: 'Borrar',
                      message: 'Borraremos «${about.title}» de tus talentos.',
                      confirmLabel: 'Sí, borrar',
                      onConfirm: () => _then(repository.delete),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
