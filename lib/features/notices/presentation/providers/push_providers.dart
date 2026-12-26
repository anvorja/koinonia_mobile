import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../data/datasources/phone_push.dart';
import '../../data/repositories/push_repository_impl.dart';
import '../../domain/repositories/push_repository.dart';

final phonePushProvider = Provider<PhonePush>((ref) => FirebasePhonePush());

final pushRepositoryProvider = Provider<PushRepository>(
  (ref) => PushRepositoryImpl(
    ref.watch(phonePushProvider),
    ref.watch(apiClientProvider),
    ref.watch(preferencesProvider),
  ),
);

/// Null when this version of the app cannot receive them.
final pushOnProvider = FutureProvider.autoDispose<bool?>((ref) async {
  final push = ref.watch(pushRepositoryProvider);
  return await push.isAvailable() ? push.isOn : null;
});
