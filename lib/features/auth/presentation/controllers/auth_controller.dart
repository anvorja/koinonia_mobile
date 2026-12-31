import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_failure.dart';
import '../../../notices/presentation/providers/push_providers.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_providers.dart';

/// Changes when someone signs in or out, so personal data is read again.
final sessionChangesProvider = NotifierProvider<SessionChanges, int>(
  SessionChanges.new,
);

class SessionChanges extends Notifier<int> {
  @override
  int build() => 0;

  void notify() => state++;
}

/// The lock of the phone changed, and their session was closed for it.
final lockChangedProvider = NotifierProvider<LockChanged, bool>(
  LockChanged.new,
);

class LockChanged extends Notifier<bool> {
  @override
  bool build() => false;

  void set({required bool changed}) => state = changed;
}

final authControllerProvider = AsyncNotifierProvider<AuthController, Account?>(
  AuthController.new,
);

/// Whether this account looks at the community without taking part. The server
/// shows it the same as everyone and refuses the rest; here the buttons go away.
final watchingProvider = Provider<bool>((ref) {
  final account = ref.watch(authControllerProvider).value;
  return account != null && account.technical && !account.secondFactorNeeded;
});

/// The email this person signs in with.
final ownEmailProvider = FutureProvider<String?>((ref) {
  // The account is read first, and renews the session if it was old.
  ref.watch(authControllerProvider);
  return ref.watch(authRepositoryProvider).email();
});

/// The account of the person using the app; null for a visitor.
class AuthController extends AsyncNotifier<Account?> {
  @override
  Future<Account?> build() async {
    ref.watch(sessionChangesProvider);
    final repository = ref.watch(authRepositoryProvider);
    final guard = ref.watch(lockGuardProvider);
    // Someone may add a finger while the app is behind.
    final listener = AppLifecycleListener(
      onShow: () async {
        if (await repository.hasSession() &&
            await guard.changed() &&
            ref.mounted) {
          ref.read(sessionChangesProvider.notifier).notify();
        }
      },
    );
    ref.onDispose(listener.dispose);
    final changed = await guard.changed();
    if (changed && await repository.hasSession()) await _expel(repository);
    if (ref.mounted) {
      ref.read(lockChangedProvider.notifier).set(changed: changed);
    }
    if (!await repository.hasSession()) return null;
    try {
      return await repository.fetchAccount();
    } on AppFailure catch (failure) {
      if (failure.status == 401) return null;
      rethrow;
    }
  }

  Future<void> _expel(AuthRepository repository) async {
    try {
      // It needs the session, and must not leave them inside while it waits.
      await ref
          .read(pushRepositoryProvider)
          .turnOff()
          .timeout(const Duration(seconds: 3));
    } on Exception {
      // The notices say nothing private.
    }
    await repository.expel();
  }

  Future<void> signIn({bool secondFactor = false}) async {
    final repository = ref.read(authRepositoryProvider);
    if (await repository.signIn(secondFactor: secondFactor)) {
      await ref.read(lockGuardProvider).remember();
      ref.read(sessionChangesProvider.notifier).notify();
    }
  }

  Future<void> signOut() async {
    // While there is still a session to tell the server.
    await ref.read(pushRepositoryProvider).turnOff();
    await ref.read(authRepositoryProvider).signOut();
    await ref.read(lockGuardProvider).forget();
    ref.read(sessionChangesProvider.notifier).notify();
  }

  Future<void> changePassword() async {
    await ref.read(pushRepositoryProvider).turnOff();
    try {
      if (await ref.read(authRepositoryProvider).changePassword()) {
        await ref.read(lockGuardProvider).remember();
      }
    } finally {
      // Whatever happened, who is there may be another one now.
      ref.read(sessionChangesProvider.notifier).notify();
    }
  }

  void replace(Account account) => state = AsyncData(account);
}
