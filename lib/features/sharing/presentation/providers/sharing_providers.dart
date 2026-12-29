import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../office/presentation/providers/office_providers.dart';
import '../../data/repositories/sharing_repository_impl.dart';
import '../../domain/entities/sharing.dart';
import '../../domain/repositories/sharing_repository.dart';

final sharingRepositoryProvider = Provider<SharingRepository>(
  (ref) => SharingRepositoryImpl(ref.watch(apiClientProvider)),
);

// Personal: forgotten when nobody looks, so it never reaches the next person
// who signs in on this phone.
final catalogueProvider = FutureProvider.autoDispose<Catalogue>(
  (ref) => ref.watch(sharingRepositoryProvider).catalogue(),
);

final ownSharingProvider = FutureProvider.autoDispose<OwnSharing>(
  (ref) => ref.watch(sharingRepositoryProvider).own(),
);

final medicinesProvider = FutureProvider.autoDispose<MedicinesToCheck>(
  (ref) => ref.watch(sharingRepositoryProvider).medicines(),
);

final sharingDeskProvider = FutureProvider.autoDispose<SharingDesk>(
  (ref) => ref.watch(sharingRepositoryProvider).desk(),
);

/// Does something and reads again, also after a failure: what is on the screen
/// may be out of date.
Future<void> changeSharing(
  BuildContext context,
  Future<void> Function(SharingRepository sharing) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(sharingRepositoryProvider));
  } finally {
    container
      ..invalidate(catalogueProvider)
      ..invalidate(ownSharingProvider)
      ..invalidate(medicinesProvider)
      ..invalidate(sharingDeskProvider)
      ..invalidate(waitingWorkProvider);
  }
}
