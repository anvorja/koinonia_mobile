import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../../core/widgets/keep_reading.dart';
import '../../data/repositories/assistant_repository_impl.dart';
import '../../domain/entities/assistant.dart';
import '../../domain/entities/assistant_control.dart';
import '../../domain/entities/trial.dart';
import '../../domain/repositories/assistant_repository.dart';

final assistantRepositoryProvider = Provider<AssistantRepository>(
  (ref) => AssistantRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final assistantProvider = FutureProvider.autoDispose<Assistant>(
  (ref) => ref.watch(assistantRepositoryProvider).mine(),
);

final receivedQuestionsProvider =
    FutureProvider.autoDispose<List<SentQuestion>>(
      (ref) => ref.watch(assistantRepositoryProvider).received(),
    );

final assistantControlProvider = FutureProvider.autoDispose<AssistantControl>((
  ref,
) {
  keepReading(ref, const Duration(seconds: 30));
  return ref.watch(assistantRepositoryProvider).control();
});

final trialsProvider = FutureProvider.autoDispose<List<Trial>>(
  (ref) => ref.watch(assistantRepositoryProvider).trials(),
);

final trialProvider = FutureProvider.autoDispose.family<TrialDetail, String>(
  (ref, id) => ref.watch(assistantRepositoryProvider).trial(id),
);

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeAssistant(
  BuildContext context,
  Future<void> Function(AssistantRepository assistant) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(assistantRepositoryProvider));
  } finally {
    container
      ..invalidate(assistantProvider)
      ..invalidate(receivedQuestionsProvider)
      ..invalidate(assistantControlProvider)
      ..invalidate(trialsProvider)
      ..invalidate(trialProvider);
  }
}
