import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/repositories/notices_repository_impl.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_choice.dart';
import '../../domain/repositories/notices_repository.dart';

final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) => NoticesRepositoryImpl(ref.watch(apiClientProvider)),
);

const _often = Duration(seconds: 15);

/// Of the person who signed in, and of nobody else: it is read again with each
/// account, each time the app comes back to the front, and every few seconds
/// while it is there: not everyone turned on the notices of the phone.
final inboxProvider = FutureProvider.autoDispose<Inbox>((ref) async {
  final code = ref.watch(
    authControllerProvider.select((auth) => auth.value?.code),
  );
  if (code == null) return Inbox.empty;
  final again = Timer(_often, ref.invalidateSelf);
  final listener = AppLifecycleListener(
    onHide: again.cancel,
    onResume: ref.invalidateSelf,
  );
  ref
    ..onDispose(again.cancel)
    ..onDispose(listener.dispose);
  return ref.watch(noticesRepositoryProvider).inbox();
});

/// Without those of the office for who has no role in it.
final noticeChoicesProvider = FutureProvider.autoDispose<List<NoticeChoice>>((
  ref,
) async {
  final office = ref.watch(
    authControllerProvider.select((auth) => auth.value?.opensOffice ?? false),
  );
  final choices = await ref.watch(noticesRepositoryProvider).choices();
  return [...choices.where((choice) => office || !choice.office)];
});
