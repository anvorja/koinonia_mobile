import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/prayer_repository_impl.dart';
import '../../domain/entities/prayer.dart';
import '../../domain/repositories/prayer_repository.dart';

final prayerRepositoryProvider = Provider<PrayerRepository>(
  (ref) => PrayerRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final prayerBoardProvider = FutureProvider.autoDispose<PrayerBoard>(
  (ref) => ref.watch(prayerRepositoryProvider).board(),
);

final ownPrayersProvider = FutureProvider.autoDispose<List<OwnPrayer>>(
  (ref) => ref.watch(prayerRepositoryProvider).own(),
);

final prayerGroupsProvider = FutureProvider.autoDispose<List<PrayerGroup>>(
  (ref) => ref.watch(prayerRepositoryProvider).groups(),
);

/// Runs [action] and reads everything again, also after a failure: what is on
/// the screen may be out of date.
Future<void> changePrayers(
  ProviderContainer container,
  Future<void> Function() action,
) async {
  try {
    await action();
  } finally {
    container
      ..invalidate(prayerBoardProvider)
      ..invalidate(ownPrayersProvider);
  }
}
