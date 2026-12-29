import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/market_repository_impl.dart';
import '../../domain/entities/market.dart';
import '../../domain/repositories/market_repository.dart';

final marketRepositoryProvider = Provider<MarketRepository>(
  (ref) => MarketRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final marketProvider = FutureProvider.autoDispose<Market>(
  (ref) => ref.watch(marketRepositoryProvider).all(),
);

final marketBoardProvider = FutureProvider.autoDispose<List<ReviewedAd>>(
  (ref) => ref.watch(marketRepositoryProvider).board(),
);

final receivedProvider = FutureProvider.autoDispose
    .family<List<ReceivedApplication>, String>(
      (ref, adId) => ref.watch(marketRepositoryProvider).received(adId),
    );

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeMarket(
  BuildContext context,
  Future<void> Function(MarketRepository market) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(marketRepositoryProvider));
  } finally {
    container
      ..invalidate(marketProvider)
      ..invalidate(marketBoardProvider)
      ..invalidate(receivedProvider);
  }
}
