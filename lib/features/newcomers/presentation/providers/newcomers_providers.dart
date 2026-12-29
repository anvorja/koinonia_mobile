import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../office/presentation/providers/office_providers.dart';
import '../../data/repositories/newcomers_repository_impl.dart';
import '../../domain/entities/newcomer.dart';
import '../../domain/repositories/newcomers_repository.dart';

final newcomersRepositoryProvider = Provider<NewcomersRepository>(
  (ref) => NewcomersRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final companyProvider = FutureProvider.autoDispose<Company?>(
  (ref) => ref.watch(newcomersRepositoryProvider).own(),
);

final newcomerDeskProvider = FutureProvider.autoDispose<NewcomerDesk>(
  (ref) => ref.watch(newcomersRepositoryProvider).desk(),
);

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeNewcomers(
  BuildContext context,
  Future<void> Function(NewcomersRepository newcomers) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(newcomersRepositoryProvider));
  } finally {
    container
      ..invalidate(companyProvider)
      ..invalidate(newcomerDeskProvider)
      ..invalidate(waitingWorkProvider);
  }
}
