import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/nearby_repository_impl.dart';
import '../../domain/entities/nearby.dart';
import '../../domain/repositories/nearby_repository.dart';

final nearbyRepositoryProvider = Provider<NearbyRepository>((ref) {
  final files = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  ref.onDispose(files.close);
  return NearbyRepositoryImpl(
    ref.watch(apiClientProvider),
    files,
    ref.watch(appConfigProvider).mapUrl,
  );
});

// Personal: forgotten when the page closes, so it never reaches the next
// person who signs in on this phone.
final ownNearbyProvider = FutureProvider.autoDispose<OwnNearby>(
  (ref) => ref.watch(nearbyRepositoryProvider).own(),
);

final neighboursProvider = FutureProvider.autoDispose
    .family<Neighbours, Closeness>(
      (ref, within) => ref.watch(nearbyRepositoryProvider).search(within),
    );

final everyoneProvider = FutureProvider.autoDispose<Neighbours>(
  (ref) => ref.watch(nearbyRepositoryProvider).everyone(),
);

final mapStyleProvider = FutureProvider.autoDispose.family<String, bool>(
  (ref, dark) => ref.watch(nearbyRepositoryProvider).mapStyle(dark: dark),
);

/// Changes the home and reads everything again. Any answer, good or bad, may
/// mean that the screen is out of date.
Future<void> changeHome(
  BuildContext context,
  Future<void> Function(NearbyRepository nearby) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(nearbyRepositoryProvider));
  } finally {
    container
      ..invalidate(ownNearbyProvider)
      ..invalidate(neighboursProvider);
  }
}
