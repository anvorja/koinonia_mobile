import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/planner_repository_impl.dart';
import '../../domain/repositories/planner_repository.dart';

final plannerRepositoryProvider = Provider<PlannerRepository>(
  (ref) => PlannerRepositoryImpl(ref.watch(apiClientProvider)),
);

final openCallsProvider = FutureProvider.autoDispose<List<String>>(
  (ref) => ref.watch(plannerRepositoryProvider).openCalls(),
);
