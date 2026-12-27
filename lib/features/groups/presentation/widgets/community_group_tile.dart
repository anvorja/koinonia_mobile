import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/group.dart';
import '../group_labels.dart';
import '../providers/groups_providers.dart';
import 'form_buttons.dart';

class CommunityGroupTile extends ConsumerStatefulWidget {
  const CommunityGroupTile({
    super.key,
    required this.group,
    required this.ready,
  });

  final CommunityGroup group;

  /// Nothing is missing to ask.
  final bool ready;

  @override
  ConsumerState<CommunityGroupTile> createState() => _CommunityGroupTileState();
}

class _CommunityGroupTileState extends ConsumerState<CommunityGroupTile>
    with Attempt {
  final _message = TextEditingController();
  bool _writing = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = ref.read(groupsRepositoryProvider);
    FocusScope.of(context).unfocus();
    final done = await attempt(
      () => changeGroups(
        container,
        () => repository.ask(widget.group.id, _message.text),
      ),
    );
    if (done && mounted) setState(() => _writing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final group = widget.group;
    final about = group.about;
    final standing = group.leading
        ? 'Eres líder de este grupo. Míralo en «Tus grupos».'
        : switch (group.status) {
            MemberStatus.inside =>
              'Estás en este grupo. La dirección está en «Tus grupos».',
            MemberStatus.asked => 'Ya pediste ingreso. El líder te responderá.',
            MemberStatus.declined =>
              'Por ahora no puedes pedir ingreso a este grupo.',
            null => null,
          };
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(about.name, style: theme.textTheme.titleMedium),
          Text(
            '${about.zone}. ${describeWhen(about)}',
            style: theme.textTheme.labelLarge,
          ),
          Text(about.about),
          Text(
            '${describeLeaders(group.leaders)}. ${describeSpots(group.spots)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (standing != null)
            Text(standing)
          else if (_writing) ...[
            LabeledField(
              label: 'Mensaje para el líder (opcional)',
              controller: _message,
              maxLength: 300,
              maxLines: 5,
              help:
                  'El líder verá tu nombre y este mensaje. Si te acepta, '
                  'verás la dirección.',
            ),
            if (error case final error?) FormError(error),
            FormButtons(
              label: 'Enviar solicitud',
              busy: busy,
              onSend: _ask,
              onBack: () => setState(() {
                _writing = false;
                error = null;
              }),
            ),
          ] else if (widget.ready &&
              group.spots > 0 &&
              group.leaders.isNotEmpty)
            Semantics(
              label: 'Pedir ingreso a ${about.name}',
              button: true,
              excludeSemantics: true,
              onTap: () => setState(() => _writing = true),
              child: OutlinedButton(
                onPressed: () => setState(() => _writing = true),
                child: const Text('Pedir ingreso'),
              ),
            ),
        ],
      ),
    );
  }
}
