import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/volunteers_repository_impl.dart';
import '../../domain/entities/volunteering.dart';
import '../../domain/repositories/volunteers_repository.dart';

final volunteersRepositoryProvider = Provider<VolunteersRepository>(
  (ref) => VolunteersRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final volunteerBoardProvider = FutureProvider.autoDispose<VolunteerBoard>(
  (ref) => ref.watch(volunteersRepositoryProvider).board(),
);

final serviceDeskProvider = FutureProvider.autoDispose<ServiceDesk>(
  (ref) => ref.watch(volunteersRepositoryProvider).desk(),
);

final volunteersProvider = FutureProvider.autoDispose
    .family<List<Volunteer>, String>(
      (ref, id) => ref.watch(volunteersRepositoryProvider).people(id),
    );

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeVolunteers(
  BuildContext context,
  Future<void> Function(VolunteersRepository volunteers) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(volunteersRepositoryProvider));
  } finally {
    container
      ..invalidate(volunteerBoardProvider)
      ..invalidate(serviceDeskProvider)
      ..invalidate(volunteersProvider);
  }
}
