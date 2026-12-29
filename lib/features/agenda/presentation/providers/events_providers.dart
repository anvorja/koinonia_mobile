import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/church_event.dart';
import '../../domain/repositories/events_repository.dart';

final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) => EventsRepositoryImpl(ref.watch(apiClientProvider)),
);

final eventsProvider = FutureProvider<List<ChurchEvent>>((ref) {
  ref.watch(sessionChangesProvider);
  return ref.watch(eventsRepositoryProvider).upcoming();
});

/// Where this person has a place; null for who cannot have one.
final ownSignUpsProvider = FutureProvider<OwnSignUps?>((ref) async {
  final account = await ref.watch(authControllerProvider.future);
  if (account == null || account.technical) return null;
  return ref.watch(eventsRepositoryProvider).ownSignUps();
});
