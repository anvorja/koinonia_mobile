import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/family_repository_impl.dart';
import '../../domain/entities/family.dart';
import '../../domain/repositories/family_repository.dart';

final familyRepositoryProvider = Provider<FamilyRepository>(
  (ref) => FamilyRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final familyProvider = FutureProvider.autoDispose<Family>(
  (ref) => ref.watch(familyRepositoryProvider).read(),
);

/// How many wait for an answer. Apart from [familyProvider], because the home
/// page stays open all the time.
final waitingFamilyProvider = FutureProvider.autoDispose<int>(
  (ref) async => (await ref.watch(familyRepositoryProvider).read()).waiting,
);

/// Does something and reads the family again. Any answer, good or bad, may mean
/// that the screen is out of date.
Future<void> changeFamily(
  BuildContext context,
  Future<void> Function(FamilyRepository family) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(familyRepositoryProvider));
  } finally {
    container
      ..invalidate(familyProvider)
      ..invalidate(waitingFamilyProvider);
  }
}
