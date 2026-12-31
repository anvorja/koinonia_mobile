import 'package:dio/dio.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/datasources/device_lock_guard.dart';
import '../../data/datasources/identity_client.dart';
import '../../data/datasources/session_manager.dart';
import '../../data/datasources/token_store.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/lock_guard.dart';

final sessionManagerProvider = Provider<SessionManager>((ref) {
  // Apart from the one of the server, which never sees these tokens leave.
  final http = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );
  ref.onDispose(http.close);
  return SessionManager(
    const SecureTokenStore(FlutterSecureStorage()),
    OidcIdentityClient(
      const FlutterAppAuth(),
      ref.watch(appConfigProvider),
      http,
    ),
  );
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(sessionManagerProvider),
    ref.watch(apiClientProvider),
  ),
);

final lockGuardProvider = Provider<LockGuard>((ref) => const DeviceLockGuard());
