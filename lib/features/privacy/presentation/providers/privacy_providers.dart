import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/privacy_repository_impl.dart';
import '../../domain/entities/own_data.dart';
import '../../domain/entities/privacy.dart';
import '../../domain/repositories/privacy_repository.dart';

final privacyRepositoryProvider = Provider<PrivacyRepository>(
  (ref) => PrivacyRepositoryImpl(ref.watch(apiClientProvider)),
);

final policyProvider = FutureProvider.autoDispose<Policy>(
  (ref) => ref.watch(privacyRepositoryProvider).policy(),
);

// Personal: forgotten when the page closes, so it never reaches the next
// person who signs in on this phone.
final privacyProvider = FutureProvider.autoDispose<Privacy>(
  (ref) => ref.watch(privacyRepositoryProvider).privacy(),
);

final ownDataProvider = FutureProvider.autoDispose<OwnData>(
  (ref) => ref.watch(privacyRepositoryProvider).ownData(),
);

/// The church registered this person and they have not looked at it yet. Apart
/// from [ownDataProvider], because the home page stays open all the time.
final reviewPendingProvider = FutureProvider.autoDispose<bool>((ref) async {
  final own = await ref.watch(privacyRepositoryProvider).ownData();
  return own.official?.reviewed == false;
});
