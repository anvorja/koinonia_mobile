import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/manual_repository_impl.dart';
import '../../domain/entities/chapter.dart';
import '../../domain/repositories/manual_repository.dart';

final manualRepositoryProvider = Provider<ManualRepository>(
  (ref) => ManualRepositoryImpl(ref.watch(apiClientProvider)),
);

// It depends on the roles, so it never reaches the next person who signs in.
final manualProvider = FutureProvider.autoDispose<List<Chapter>>(
  (ref) => ref.watch(manualRepositoryProvider).chapters(),
);
