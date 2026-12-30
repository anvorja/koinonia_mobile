import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../../core/widgets/keep_reading.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/welcome_repository_impl.dart';
import '../../domain/entities/church.dart';
import '../../domain/entities/welcome_content.dart';
import '../../domain/repositories/welcome_repository.dart';

final welcomeRepositoryProvider = Provider<WelcomeRepository>(
  (ref) => WelcomeRepositoryImpl(ref.watch(apiClientProvider)),
);

final welcomeContentsProvider = FutureProvider<List<WelcomeContent>>(
  (ref) => ref.watch(welcomeRepositoryProvider).contents(),
);

/// The office may close on any day, and the app can stay open for many.
final churchProvider = FutureProvider<Church>((ref) {
  keepReading(ref, const Duration(minutes: 10));
  return ref.watch(welcomeRepositoryProvider).church();
});

/// Its people see the numbers of the others, so only who signed in may ask to
/// join. Who runs the platform takes no part in the community.
final churchGroupProvider = FutureProvider<String?>((ref) async {
  final account = ref.watch(authControllerProvider).value;
  return account == null || account.technical
      ? null
      : ref.watch(welcomeRepositoryProvider).groupLink();
});
