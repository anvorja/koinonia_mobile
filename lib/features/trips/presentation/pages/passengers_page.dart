import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/trip.dart';
import '../providers/trips_providers.dart';
import '../trip_labels.dart';
import '../widgets/passenger_tile.dart';

class PassengersPage extends ConsumerWidget {
  const PassengersPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = passengersProvider(id);
    final trip = ref
        .watch(tripBoardProvider)
        .value
        ?.trips
        .where((each) => each.id == id)
        .firstOrNull;
    return SubPage(
      title: 'Personas del viaje',
      description: trip == null
          ? null
          : '${trip.event}. ${describeLeaving(trip.leavesAt)}. '
                '${describeFree(trip.spots)}.',
      onRefresh: () async => ref.invalidate(provider),
      children: [
        AsyncSection<Passenger>(
          value: ref.watch(provider),
          empty: 'Todavía nadie ha pedido cupo.',
          onRetry: () => ref.invalidate(provider),
          // Whoever waits for an answer goes first.
          builder: (people) => Panel(
            children: [
              for (final status in SeatStatus.values)
                for (final passenger in people)
                  if (passenger.status == status)
                    PassengerTile(
                      key: ValueKey(passenger.accountId),
                      tripId: id,
                      passenger: passenger,
                      open: trip?.open == true,
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
