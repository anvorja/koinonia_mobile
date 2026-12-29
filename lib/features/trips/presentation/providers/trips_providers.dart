import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/trips_repository_impl.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trips_repository.dart';

final tripsRepositoryProvider = Provider<TripsRepository>(
  (ref) => TripsRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final tripBoardProvider = FutureProvider.autoDispose<TripBoard>(
  (ref) => ref.watch(tripsRepositoryProvider).board(),
);

final passengersProvider = FutureProvider.autoDispose
    .family<List<Passenger>, String>(
      (ref, id) => ref.watch(tripsRepositoryProvider).people(id),
    );

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeTrips(
  BuildContext context,
  Future<void> Function(TripsRepository trips) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(tripsRepositoryProvider));
  } finally {
    container
      ..invalidate(tripBoardProvider)
      ..invalidate(passengersProvider);
  }
}
