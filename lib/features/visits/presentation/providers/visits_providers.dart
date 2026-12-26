import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/visits_repository_impl.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visits_repository.dart';

final visitsRepositoryProvider = Provider<VisitsRepository>(
  (ref) => VisitsRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when the page closes, so it never reaches the next
// person who signs in on this phone.
final ownVisitProvider = FutureProvider.autoDispose<OwnVisit?>(
  (ref) => ref.watch(visitsRepositoryProvider).own(),
);

/// Only someone with a role visits others.
final assignedVisitsProvider = FutureProvider.autoDispose<List<AssignedVisit>>((
  ref,
) async {
  final visits = ref.watch(
    authControllerProvider.select(
      (auth) => auth.value?.roles.isNotEmpty ?? false,
    ),
  );
  return visits ? ref.watch(visitsRepositoryProvider).assigned() : const [];
});

/// Does something and reads the visits again. Any answer, good or bad, may mean
/// that the screen is out of date.
Future<void> changeVisits(
  BuildContext context,
  Future<void> Function(VisitsRepository visits) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(visitsRepositoryProvider));
  } finally {
    container
      ..invalidate(ownVisitProvider)
      ..invalidate(assignedVisitsProvider);
  }
}
