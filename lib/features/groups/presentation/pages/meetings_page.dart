import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/meeting.dart';
import '../providers/groups_providers.dart';
import '../widgets/meeting_form.dart';
import '../widgets/meeting_tile.dart';

class MeetingsPage extends ConsumerStatefulWidget {
  const MeetingsPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<MeetingsPage> createState() => _MeetingsPageState();
}

class _MeetingsPageState extends ConsumerState<MeetingsPage> {
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final provider = groupMeetingsProvider(widget.id);
    final value = ref.watch(provider);
    final agenda = value.value;
    return SubPage(
      title: 'Reuniones',
      description: agenda?.leading == true
          ? 'Solo tú ves quién va. Responder es voluntario.'
          : agenda?.member == true
          ? 'Si quieres, dile al líder si vas. Solo el líder ve tu respuesta, '
                'y se borra al día siguiente.'
          : null,
      onRefresh: () async => ref.invalidate(provider),
      children: [
        if (agenda?.leading == true) ...[
          if (_adding)
            MeetingForm(
              groupId: widget.id,
              onClose: () => setState(() => _adding = false),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () => setState(() => _adding = true),
                child: const Text('Agregar una reunión'),
              ),
            ),
          const SizedBox(height: 24),
        ],
        AsyncSection<Meeting>(
          value: value.whenData((agenda) => agenda.meetings),
          empty: 'No hay reuniones programadas.',
          onRetry: () => ref.invalidate(provider),
          builder: (meetings) => Panel(
            children: [
              for (final meeting in meetings)
                MeetingTile(
                  key: ValueKey(meeting.day),
                  groupId: widget.id,
                  meeting: meeting,
                  agenda: agenda!,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
