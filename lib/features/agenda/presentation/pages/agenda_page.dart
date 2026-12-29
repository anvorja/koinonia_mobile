import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/page_body.dart';
import '../providers/events_providers.dart';
import '../widgets/directions.dart';
import '../widgets/event_list.dart';

class AgendaPage extends ConsumerWidget {
  const AgendaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => PageBody(
    title: 'Agenda',
    description: 'Los próximos encuentros de la iglesia.',
    onRefresh: () async {
      try {
        ref
          ..invalidate(ownSignUpsProvider)
          ..invalidate(eventsProvider);
        await ref.read(eventsProvider.future);
      } on Exception {
        // The list itself explains the failure.
      }
    },
    children: const [EventList(), SizedBox(height: 12), WhereWeAre()],
  );
}
