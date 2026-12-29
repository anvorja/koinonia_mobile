import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/whats_app_group.dart';
import '../../domain/entities/group.dart';
import '../group_labels.dart';
import '../providers/groups_providers.dart';
import 'chat_form.dart';
import 'group_form.dart';
import 'host_answer.dart';
import 'move_form.dart';

enum _Open { details, home, chat }

class OwnGroupTile extends ConsumerStatefulWidget {
  const OwnGroupTile({super.key, required this.group});

  final OwnGroup group;

  @override
  ConsumerState<OwnGroupTile> createState() => _OwnGroupTileState();
}

class _OwnGroupTileState extends ConsumerState<OwnGroupTile> {
  _Open? _open;

  void _close() => setState(() => _open = null);

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    if (_open == _Open.details) {
      return Padding(
        padding: AppTheme.blockPadding,
        child: GroupForm(group: group, onClose: _close),
      );
    }
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          ..._about(context, group),
          if (group.hosting && !group.hostAgreed && !group.rejected)
            HostAnswer(group.id),
          if (group.chat case final chat? when _open != _Open.chat)
            WhatsAppGroup(chat),
          if (_open == _Open.home)
            MoveForm(group: group, onClose: _close)
          else if (_open == _Open.chat)
            ChatForm(group: group, onClose: _close)
          else
            Wrap(spacing: 12, runSpacing: 4, children: _actions(group)),
        ],
      ),
    );
  }

  List<Widget> _about(BuildContext context, OwnGroup group) {
    final theme = Theme.of(context);
    final note = group.pausedWhy ?? group.note;
    return [
      Text(group.about.name, style: theme.textTheme.titleMedium),
      Text(
        '${describeState(group)}${note == null ? '' : ': $note'}',
        style: theme.textTheme.labelLarge,
      ),
      Text('${group.about.zone}. ${describeWhen(group.about)}'),
      if (group.place case final place?) Text('Dirección: $place'),
      if (group.host case final host? when !group.hosting)
        Text(
          'En casa de $host'
          '${group.hostAgreed ? '' : ', que todavía no confirma'}',
        )
      else if (group.leading && !group.hosting)
        const Text('Todavía no hay una casa donde reunirse.'),
      if (group.waiting > 0)
        Text(
          group.waiting == 1
              ? '1 persona espera tu respuesta'
              : '${group.waiting} personas esperan tu respuesta',
          style: theme.textTheme.labelLarge,
        ),
      if (group.official && !group.paused)
        Text(
          '${describeLeaders(group.leaders)}. ${describeSpots(group.spots)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
    ];
  }

  List<Widget> _actions(OwnGroup group) {
    final repository = ref.watch(groupsRepositoryProvider);
    Future<void> change(Future<void> Function() action) =>
        changeGroups(ProviderScope.containerOf(context, listen: false), action);
    void openMembers() => context.go('/inicio/grupos/mios/${group.id}');
    final inside = group.status == MemberStatus.inside;
    return [
      if (group.meets)
        OutlinedButton(
          onPressed: () =>
              context.go('/inicio/grupos/mios/${group.id}/reuniones'),
          child: const Text('Reuniones'),
        ),
      if (group.leading)
        if (group.waiting > 0)
          FilledButton(
            onPressed: openMembers,
            child: const Text('Personas del grupo'),
          )
        else
          OutlinedButton(
            onPressed: openMembers,
            child: const Text('Personas del grupo'),
          ),
      if (!group.rejected &&
          (group.official ? group.leading : group.proposed)) ...[
        OutlinedButton(
          onPressed: () => setState(() => _open = _Open.details),
          child: const Text('Cambiar'),
        ),
        OutlinedButton(
          onPressed: () => setState(() => _open = _Open.home),
          child: const Text('Cambiar la casa'),
        ),
        if (group.official)
          OutlinedButton(
            onPressed: () => setState(() => _open = _Open.chat),
            child: const Text('Grupo de WhatsApp'),
          ),
      ],
      if (group.hosting && group.hostAgreed && !group.rejected)
        ConfirmButton(
          removes: true,
          label: 'Dejar de recibirlo',
          message:
              'Tu dirección se borra ahora, y el líder tendrá que buscar otra '
              'casa.',
          confirmLabel: 'Sí, dejar de recibirlo',
          onConfirm: () => change(() => repository.stopHosting(group.id)),
        ),
      if (!group.official && group.proposed)
        ConfirmButton(
          removes: true,
          label: 'Retirar la propuesta',
          message: 'La borramos ahora y para siempre, con la dirección.',
          confirmLabel: 'Sí, retirarla',
          onConfirm: () => change(() => repository.withdraw(group.id)),
        ),
      if (inside || group.status == MemberStatus.asked)
        ConfirmButton(
          removes: true,
          label: inside ? 'Salir del grupo' : 'Retirar mi solicitud',
          message: inside
              ? 'Dejas de ver la dirección. Para volver, tendrás que pedir '
                    'ingreso otra vez.'
              : 'El líder deja de verla. Puedes volver a pedir ingreso cuando '
                    'quieras.',
          confirmLabel: inside ? 'Sí, salir' : 'Sí, retirarla',
          onConfirm: () => change(() => repository.leave(group.id)),
        ),
    ];
  }
}
