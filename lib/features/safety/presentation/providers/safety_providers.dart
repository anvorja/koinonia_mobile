import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../privacy/domain/entities/community_person.dart';
import '../../data/repositories/safety_repository_impl.dart';
import '../../domain/entities/safety_report.dart';
import '../../domain/repositories/safety_repository.dart';

final safetyRepositoryProvider = Provider<SafetyRepository>(
  (ref) => SafetyRepositoryImpl(ref.watch(apiClientProvider)),
);

/// All of them are forgotten when nobody looks, so they never reach the next
/// person who signs in on this phone.
final ownReportsProvider = FutureProvider.autoDispose<List<SafetyReport>>(
  (ref) => ref.watch(safetyRepositoryProvider).reports(),
);

final blockedProvider = FutureProvider.autoDispose<List<BlockedPerson>>(
  (ref) => ref.watch(safetyRepositoryProvider).blocked(),
);

final communityPersonProvider = FutureProvider.autoDispose
    .family<CommunityPerson, String>(
      (ref, id) => ref.watch(safetyRepositoryProvider).person(id),
    );
