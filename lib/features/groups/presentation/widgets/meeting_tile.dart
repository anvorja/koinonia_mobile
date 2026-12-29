import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/attempt.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/meeting.dart';
import '../group_labels.dart';
import '../providers/groups_providers.dart';
import 'meeting_form.dart';

class MeetingTile extends ConsumerStatefulWidget {
  const MeetingTile({
    super.key,
    required this.groupId,
    required this.meeting,
    required this.agenda,
  });

  final String groupId;
  final Meeting meeting;
  final MeetingAgenda agenda;

  @override
  ConsumerState<MeetingTile> createState() => _MeetingTileState();
}

class _MeetingTileState extends ConsumerState<MeetingTile> with Attempt {
  bool _editing = false;

  Future<void> _change(Future<void> Function() action) =>
      changeGroups(ProviderScope.containerOf(context, listen: false), action);

  Future<void> _answer(bool? going) => attempt(
    () => _change(
      () => ref
          .read(groupsRepositoryProvider)
          .attend(widget.groupId, widget.meeting.day, going: going),
    ),
  );

  Future<void> _plan({required bool cancelled}) => _change(
    () => ref
        .read(groupsRepositoryProvider)
        .plan(
          widget.groupId,
          MeetingPlan(
            day: widget.meeting.day,
            time: widget.meeting.time,
            topic: widget.meeting.topic ?? '',
            cancelled: cancelled,
          ),
        ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final MeetingTile(:meeting, :agenda) = widget;
    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(describeDay(meeting.day), style: theme.textTheme.titleMedium),
          if (_editing)
            MeetingForm(
              groupId: widget.groupId,
              meeting: meeting,
              onClose: () => setState(() => _editing = false),
            )
          else ...[
            Text(
              meeting.cancelled ? 'Cancelada' : describeHour(meeting.time),
              style: theme.textTheme.labelLarge,
            ),
            if (meeting.topic case final topic?) Text('Tema: $topic'),
            if (meeting.replies case final replies? when !meeting.cancelled)
              ..._replies(replies),
            if (error case final error?) FormError(error),
            if (agenda.member && !meeting.cancelled) _choices(meeting.going),
            if (agenda.leading) _actions(meeting),
          ],
        ],
      ),
    );
  }

  List<Widget> _replies(MeetingReplies replies) => [
    if (replies.going.isEmpty && replies.notGoing.isEmpty)
      const Text('Nadie ha respondido todavía.'),
    if (replies.going.isNotEmpty)
      Text('Van ${replies.going.length}: ${replies.going.join(', ')}'),
    if (replies.notGoing.isNotEmpty)
      Text('No pueden: ${replies.notGoing.join(', ')}'),
  ];

  Widget _choices(bool? going) => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final (label, value) in const [
        ('Voy a ir', true),
        ('No puedo', false),
      ])
        ChoiceChip(
          label: Text(label),
          selected: going == value,
          onSelected: busy ? null : (_) => _answer(value),
        ),
      if (going != null)
        TextButton(
          onPressed: busy ? null : () => _answer(null),
          child: const Text('Quitar mi respuesta'),
        ),
    ],
  );

  Widget _actions(Meeting meeting) => meeting.cancelled
      ? OutlinedButton(
          onPressed: busy ? null : () => attempt(() => _plan(cancelled: false)),
          child: Text(busy ? 'Un momento…' : 'Volver a programarla'),
        )
      : Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _editing = true),
              child: const Text('Cambiar'),
            ),
            ConfirmButton(
              removes: true,
              label: 'Cancelar reunión',
              message:
                  'Las personas del grupo reciben un aviso, y se borran las '
                  'respuestas de ese día.',
              confirmLabel: 'Sí, cancelarla',
              onConfirm: () => _plan(cancelled: true),
            ),
          ],
        );
}
