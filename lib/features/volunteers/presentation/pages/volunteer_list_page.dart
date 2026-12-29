import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/volunteering.dart';
import '../providers/volunteers_providers.dart';
import '../widgets/volunteer_tile.dart';

class VolunteerListPage extends ConsumerWidget {
  const VolunteerListPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = volunteersProvider(id);
    final service = ref
        .watch(serviceDeskProvider)
        .value
        ?.services
        .where((each) => each.id == id)
        .firstOrNull;
    return SubPage(
      title: 'Personas del servicio',
      description: service == null
          ? null
          : '${service.about.title}. ${service.ministry}',
      onRefresh: () async => ref.invalidate(provider),
      children: [
        AsyncSection<Volunteer>(
          value: ref.watch(provider),
          empty: 'Todavía nadie se ha ofrecido.',
          onRetry: () => ref.invalidate(provider),
          // Whoever waits for an answer goes first.
          builder: (people) => Panel(
            children: [
              for (final status in OfferStatus.values)
                for (final volunteer in people)
                  if (volunteer.status == status)
                    VolunteerTile(
                      key: ValueKey(volunteer.accountId),
                      serviceId: id,
                      volunteer: volunteer,
                      open: service?.open == true,
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
