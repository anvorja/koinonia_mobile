import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../office/presentation/providers/office_providers.dart';
import '../../data/repositories/care_repository_impl.dart';
import '../../domain/entities/care.dart';
import '../../domain/repositories/care_repository.dart';

final careRepositoryProvider = Provider<CareRepository>(
  (ref) => CareRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final ownCareProvider = FutureProvider.autoDispose<OwnCare?>(
  (ref) => ref.watch(careRepositoryProvider).own(),
);

final assignedCareProvider = FutureProvider.autoDispose<List<AssignedCare>>(
  (ref) => ref.watch(careRepositoryProvider).assigned(),
);

final careDeskProvider = FutureProvider.autoDispose<CareDesk>(
  (ref) => ref.watch(careRepositoryProvider).desk(),
);

final careIncidentsProvider = FutureProvider.autoDispose<List<CareIncident>>(
  (ref) => ref.watch(careRepositoryProvider).incidents(),
);

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeCare(
  BuildContext context,
  Future<void> Function(CareRepository care) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(careRepositoryProvider));
  } finally {
    container
      ..invalidate(ownCareProvider)
      ..invalidate(assignedCareProvider)
      ..invalidate(careDeskProvider)
      ..invalidate(careIncidentsProvider)
      ..invalidate(waitingWorkProvider);
  }
}
