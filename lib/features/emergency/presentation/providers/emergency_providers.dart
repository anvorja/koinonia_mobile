import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/emergency_repository_impl.dart';
import '../../domain/entities/emergency.dart';
import '../../domain/repositories/emergency_repository.dart';

final emergencyRepositoryProvider = Provider<EmergencyRepository>(
  (ref) => EmergencyRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final emergenciesProvider = FutureProvider.autoDispose<CurrentEmergencies>(
  (ref) => ref.watch(emergencyRepositoryProvider).current(),
);

final emergencyTasksProvider = FutureProvider.autoDispose<List<EmergencyTask>>(
  (ref) => ref.watch(emergencyRepositoryProvider).tasks(),
);

final ledEmergenciesProvider = FutureProvider.autoDispose<List<LedEmergency>>(
  (ref) => ref.watch(emergencyRepositoryProvider).led(),
);

final emergencyBoardProvider = FutureProvider.autoDispose
    .family<EmergencyBoard, String>(
      (ref, id) => ref.watch(emergencyRepositoryProvider).board(id),
    );

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeEmergency(
  BuildContext context,
  Future<void> Function(EmergencyRepository emergencies) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(emergencyRepositoryProvider));
  } finally {
    container
      ..invalidate(emergenciesProvider)
      ..invalidate(emergencyTasksProvider)
      ..invalidate(ledEmergenciesProvider)
      ..invalidate(emergencyBoardProvider);
  }
}
