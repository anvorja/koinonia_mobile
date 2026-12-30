import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/network/network_providers.dart';
import '../../data/repositories/hymnal_repository_impl.dart';
import '../../domain/entities/hymnal.dart';
import '../../domain/repositories/hymnal_repository.dart';

final hymnalRepositoryProvider = Provider<HymnalRepository>((ref) {
  final site = Dio(
    BaseOptions(
      baseUrl: ref.watch(appConfigProvider).mapUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  ref.onDispose(site.close);
  return HymnalRepositoryImpl(
    ref.watch(apiClientProvider),
    site,
    getApplicationSupportDirectory,
  );
});

final hymnalProvider = FutureProvider<Hymnal?>(
  (ref) => ref.watch(hymnalRepositoryProvider).open(),
);

final hymnalPageProvider = FutureProvider.autoDispose.family<Uint8List, int>((
  ref,
  page,
) async {
  final hymnal = await ref.watch(hymnalProvider.future);
  return ref.watch(hymnalRepositoryProvider).page(hymnal!, page);
});

/// How much of the hymnal is in this phone.
class Keeping {
  const Keeping(this.saved, {this.busy = false, this.error});

  final int saved;
  final bool busy;
  final String? error;
}

final keepingProvider = AsyncNotifierProvider<KeepingController, Keeping>(
  KeepingController.new,
);

/// Goes on while the application is open, even on another page.
class KeepingController extends AsyncNotifier<Keeping> {
  static const _together = 4;

  @override
  Future<Keeping> build() async {
    final hymnal = await ref.watch(hymnalProvider.future);
    return Keeping(
      hymnal == null
          ? 0
          : await ref.watch(hymnalRepositoryProvider).saved(hymnal),
    );
  }

  Future<void> keepAll() async {
    final hymnal = ref.read(hymnalProvider).value;
    if (hymnal == null || (state.value?.busy ?? true)) return;
    final repository = ref.read(hymnalRepositoryProvider);
    var next = 1;
    var done = 0;
    String? error;
    state = const AsyncData(Keeping(0, busy: true));
    Future<void> work() async {
      while (next <= hymnal.pages && error == null) {
        final page = next++;
        try {
          await repository.page(hymnal, page);
          state = AsyncData(Keeping(++done, busy: true));
        } on AppFailure catch (failure) {
          error = failure.message;
        } on Exception {
          error = 'No pudimos guardarlo. Revisa si el celular tiene espacio.';
        }
      }
    }

    await Future.wait([for (var each = 0; each < _together; each++) work()]);
    state = AsyncData(Keeping(await repository.saved(hymnal), error: error));
  }
}
