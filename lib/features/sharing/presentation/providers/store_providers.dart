import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../office/presentation/providers/office_providers.dart';
import '../../data/repositories/store_repository_impl.dart';
import '../../domain/entities/store.dart';
import '../../domain/repositories/store_repository.dart';
import 'sharing_providers.dart';

final storeRepositoryProvider = Provider<StoreRepository>(
  (ref) => StoreRepositoryImpl(ref.watch(apiClientProvider)),
);

final wantedProvider = FutureProvider.autoDispose<List<Wanted>>(
  (ref) => ref.watch(storeRepositoryProvider).wanted(),
);

final ownOffersProvider = FutureProvider.autoDispose<List<OwnOffer>>(
  (ref) => ref.watch(storeRepositoryProvider).ownOffers(),
);

final storeAccessProvider = FutureProvider.autoDispose<StoreAccess>(
  (ref) => ref.watch(storeRepositoryProvider).access(),
);

final storeProvider = FutureProvider.autoDispose<Store>(
  (ref) => ref.watch(storeRepositoryProvider).store(),
);

final kitsProvider = FutureProvider.autoDispose<List<Kit>>(
  (ref) => ref.watch(storeRepositoryProvider).kits(),
);

final deliveriesProvider = FutureProvider.autoDispose<List<Delivery>>(
  (ref) => ref.watch(storeRepositoryProvider).deliveries(),
);

final handoversProvider = FutureProvider.autoDispose<List<Handover>>(
  (ref) => ref.watch(storeRepositoryProvider).handovers(),
);

final movementsProvider = FutureProvider.autoDispose
    .family<List<Movement>, String>(
      (ref, lotId) => ref.watch(storeRepositoryProvider).movements(lotId),
    );

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeStore(
  BuildContext context,
  Future<void> Function(StoreRepository store) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(storeRepositoryProvider));
  } finally {
    container
      ..invalidate(wantedProvider)
      ..invalidate(ownOffersProvider)
      ..invalidate(storeAccessProvider)
      ..invalidate(storeProvider)
      ..invalidate(kitsProvider)
      ..invalidate(deliveriesProvider)
      ..invalidate(handoversProvider)
      ..invalidate(movementsProvider)
      // What is set apart for someone also changes there.
      ..invalidate(sharingDeskProvider)
      ..invalidate(waitingWorkProvider);
  }
}
