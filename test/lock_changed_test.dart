import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/data/datasources/device_lock_guard.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/lock_guard.dart';
import 'package:koinonia_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/auth/presentation/widgets/lock_changed_notice.dart';
import 'package:koinonia_mobile/features/notices/domain/repositories/push_repository.dart';
import 'package:koinonia_mobile/features/notices/presentation/providers/push_providers.dart';

class _Auth implements AuthRepository {
  bool session = true;
  int expelled = 0;
  @override
  Future<bool> hasSession() async => session;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => session = true;
  @override
  Future<void> signOut() async => session = false;
  @override
  Future<void> expel() async {
    expelled++;
    session = false;
  }

  @override
  Future<Account> fetchAccount() async => const Account(
    displayName: 'Ana',
    code: '4AB37C9D',
    communityAccess: true,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Guard implements LockGuard {
  bool other = false;
  bool kept = true;
  @override
  Future<bool> changed() async => other;
  @override
  Future<void> remember() async => other = false;
  @override
  Future<void> forget() async => kept = false;
}

class _Push implements PushRepository {
  @override
  Future<void> turnOff() => Future.error(Exception('offline'));
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late _Auth auth;
  late _Guard guard;

  setUp(() {
    auth = _Auth();
    guard = _Guard();
  });

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          lockGuardProvider.overrideWithValue(guard),
          pushRepositoryProvider.overrideWithValue(_Push()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Consumer(
              builder: (_, ref, _) => Column(
                children: [
                  const LockChangedNotice(),
                  Text(
                    ref.watch(authControllerProvider).value?.displayName ??
                        'nadie',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('con otra huella hay que ingresar de nuevo', (tester) async {
    guard.other = true;
    await show(tester);
    expect(find.text('nadie'), findsOneWidget);
    expect(auth.expelled, 1);
    expect(find.text('Cambió el bloqueo de este celular'), findsOneWidget);
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Cambió el bloqueo de este celular'), findsNothing);
  });

  testWidgets('también si cambia con la app abierta detrás', (tester) async {
    await show(tester);
    expect(find.text('Ana'), findsOneWidget);
    guard.other = true;
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('nadie'), findsOneWidget);
    expect(auth.expelled, 1);
  });

  testWidgets('sin cambios nadie se da cuenta', (tester) async {
    await show(tester);
    expect(find.text('Ana'), findsOneWidget);
    expect(auth.expelled, 0);
  });

  testWidgets('un celular que no responde no saca a nadie', (tester) async {
    const channel = MethodChannel('com.koinonia.app/lock');
    const device = DeviceLockGuard();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'LOCK'),
    );
    expect(await device.changed(), isFalse);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'changed',
    );
    expect(await device.changed(), isTrue);
    await device.remember();
    await device.forget();
  });
}
