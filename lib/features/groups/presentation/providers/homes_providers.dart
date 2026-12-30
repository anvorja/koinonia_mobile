import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../office/presentation/providers/office_providers.dart';
import '../../data/repositories/homes_repository_impl.dart';
import '../../domain/entities/home_offer.dart';
import '../../domain/repositories/homes_repository.dart';

final homesRepositoryProvider = Provider<HomesRepository>(
  (ref) => HomesRepositoryImpl(ref.watch(apiClientProvider)),
);

final ownHomeProvider = FutureProvider.autoDispose<OwnHome>(
  (ref) => ref.watch(homesRepositoryProvider).own(),
);

final homeDeskProvider = FutureProvider.autoDispose<HomeDesk>(
  (ref) => ref.watch(homesRepositoryProvider).desk(),
);

/// Reads everything again, also after a failure: what is on the screen may be
/// out of date.
Future<void> changeHomes(
  BuildContext context,
  Future<void> Function(HomesRepository homes) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(homesRepositoryProvider));
  } finally {
    container
      ..invalidate(ownHomeProvider)
      ..invalidate(homeDeskProvider)
      ..invalidate(waitingWorkProvider);
  }
}
