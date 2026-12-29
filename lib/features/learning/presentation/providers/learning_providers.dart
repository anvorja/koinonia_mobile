import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/learning_repository_impl.dart';
import '../../domain/entities/learning.dart';
import '../../domain/repositories/learning_repository.dart';

final learningRepositoryProvider = Provider<LearningRepository>(
  (ref) => LearningRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final learningProvider = FutureProvider.autoDispose<Learning>(
  (ref) => ref.watch(learningRepositoryProvider).all(),
);

final learningBoardProvider = FutureProvider.autoDispose<LearningBoard>(
  (ref) => ref.watch(learningRepositoryProvider).board(),
);

final guestsProvider = FutureProvider.autoDispose
    .family<List<Guest>, ({String id, bool byOffice})>(
      (ref, workshop) => ref
          .watch(learningRepositoryProvider)
          .guests(workshop.id, byOffice: workshop.byOffice),
    );

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeLearning(
  BuildContext context,
  Future<void> Function(LearningRepository learning) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(learningRepositoryProvider));
  } finally {
    container
      ..invalidate(learningProvider)
      ..invalidate(learningBoardProvider)
      ..invalidate(guestsProvider);
  }
}
