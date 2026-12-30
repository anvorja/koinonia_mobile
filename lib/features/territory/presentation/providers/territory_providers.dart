import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/territory_repository_impl.dart';
import '../../domain/entities/territory.dart';
import '../../domain/repositories/territory_repository.dart';

final territoryRepositoryProvider = Provider<TerritoryRepository>(
  (ref) => TerritoryRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Public names, the same for everyone.
final areaNamesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(territoryRepositoryProvider).areas(),
);

final groupInterestProvider = FutureProvider.autoDispose<GroupInterest>(
  (ref) => ref.watch(territoryRepositoryProvider).interest(),
);

final territorialSummaryProvider =
    FutureProvider.autoDispose<TerritorialSummary>(
      (ref) => ref.watch(territoryRepositoryProvider).summary(),
    );

final distributionProvider = FutureProvider.autoDispose<Distribution>(
  (ref) => ref.watch(territoryRepositoryProvider).distribution(),
);
