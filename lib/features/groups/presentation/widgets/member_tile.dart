import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/group.dart';
import '../providers/groups_providers.dart';
import 'form_buttons.dart';

class MemberTile extends ConsumerStatefulWidget {
  const MemberTile({super.key, required this.groupId, required this.member});

  final String groupId;
  final GroupMember member;

  @override
  ConsumerState<MemberTile> createState() => _MemberTileState();
}

class _MemberTileState extends ConsumerState<MemberTile> with Attempt {
  Future<void> _change(Future<void> Function() action) =>
      changeGroups(ProviderScope.containerOf(context, listen: false), action);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final MemberTile(:groupId, :member) = widget;
    final repository = ref.watch(groupsRepositoryProvider);
    final inside = member.status == MemberStatus.inside;
    void answer({required bool accepted}) => attempt(
      () => _change(
        () => repository.answer(groupId, member.accountId, accepted: accepted),
      ),
    );
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(member.name, style: theme.textTheme.titleMedium),
          if (member.message case final message?) Text(message),
          Text(
            'Código ${member.code}. '
            '${inside ? 'En el grupo desde el' : 'Lo pidió el'} '
            '${formatDate(toChurchTime(member.since))}',
            style: quiet,
          ),
          if (error case final error?) FormError(error),
          if (inside)
            ConfirmButton(
              removes: true,
              label: 'Retirar',
              message:
                  '${member.name} deja de ver la dirección. No le decimos el '
                  'motivo. Si está en el grupo de WhatsApp, retira también a '
                  'esta persona allí: la aplicación no puede hacerlo.',
              confirmLabel: 'Sí, retirar',
              onConfirm: () =>
                  _change(() => repository.remove(groupId, member.accountId)),
            )
          else
            FormButtons(
              label: 'Aceptar',
              busy: busy,
              onSend: () => answer(accepted: true),
              back: 'No aceptar',
              onBack: () => answer(accepted: false),
            ),
        ],
      ),
    );
  }
}
