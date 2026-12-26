import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/notices_repository_impl.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notices_repository.dart';

final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => NoticesRepositoryImpl(ref.watch(apiClientProvider)),
);

/// Of the person who signed in, and of nobody else: it is read again with each
/// account, and each time the app comes back to the front.
final inboxProvider = FutureProvider.autoDispose<Inbox>((ref) async {
  final code = ref.watch(
    authControllerProvider.select((auth) => auth.value?.code),
  );
  if (code == null) return Inbox.empty;
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(listener.dispose);
  return ref.watch(noticesRepositoryProvider).inbox();
});
