import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/core/error/app_failure.dart';
import 'package:koinonia_mobile/core/network/api_client.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/controllers/auth_controller.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/notices/data/datasources/phone_push.dart';
import 'package:koinonia_mobile/features/notices/data/repositories/push_repository_impl.dart';
import 'package:koinonia_mobile/features/notices/presentation/providers/push_providers.dart';
import 'package:koinonia_mobile/features/notices/presentation/widgets/push_choice.dart';
import 'package:koinonia_mobile/features/notices/presentation/widgets/push_link.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Phone implements PhonePush {
  bool available = true;
  bool allowed = true;
  int deleted = 0;

  /// Null when Firebase does not repeat the one it already gave.
  String? next = 'phone';
  final _identifiers = StreamController<String>.broadcast();
  final arriving = StreamController<void>.broadcast();
  final opening = StreamController<void>.broadcast();

  @override
  Future<bool> start() async => available;
  @override
  Future<bool> askPermission() async => allowed;
  @override
  Future<void> register() async {
    if (next case final identifier?) _identifiers.add(identifier);
  }

  @override
  Future<void> unregister() async => deleted++;
  @override
  Stream<String> get identifiers => _identifiers.stream;
  @override
  Stream<void> get arrivals => arriving.stream;
  @override
  Stream<void> get openings => opening.stream;
}

class _Preferences implements SharedPreferencesWithCache {
  final _values = <String, Object>{};

  @override
  bool? getBool(String key) => _values[key] as bool?;
  @override
  String? getString(String key) => _values[key] as String?;
  @override
  Future<void> setString(String key, String value) async =>
      _values[key] = value;
  @override
  Future<void> setBool(String key, bool value) async => _values[key] = value;
  @override
  Future<void> remove(String key) async => _values.remove(key);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Api implements ApiClient {
  final calls = <String>[];
  bool offline = false;

  Future<T> _answer<T>(String call) async {
    if (offline) throw const AppFailure.offline();
    calls.add(call);
    return null as T;
  }

  @override
  Future<T> put<T>(String path, Object body) => _answer('PUT $path $body');
  @override
  Future<T> post<T>(String path, Object body, {Duration? wait}) =>
      _answer('POST $path $body');
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  bool session = true;

  @override
  Future<bool> hasSession() async => session;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => session = true;
  @override
  Future<void> signOut() async => session = false;
  @override
  Future<void> expel() async => session = false;
  @override
  Future<String?> email() async => null;
  @override
  Future<Account> fetchAccount() async => const Account(
    displayName: 'Ana',
    code: '4AB37C9D',
    communityAccess: true,
  );
}

const _on = 'PUT /api/v1/me/device {token: phone}';
const _off = 'POST /api/v1/me/device/removal {token: phone}';

void main() {
  late _Phone phone;
  late _Api api;
  late _Auth auth;
  late PushRepositoryImpl push;

  setUp(() {
    phone = _Phone();
    api = _Api();
    auth = _Auth();
    push = PushRepositoryImpl(phone, api, _Preferences());
  });

  test('nothing is sent until the person turns them on', () async {
    await push.refresh();
    await push.turnOff();
    expect(api.calls, isEmpty);
    expect(phone.deleted, 0);

    expect(await push.turnOn(), isTrue);
    await push.refresh();
    expect(api.calls, [_on, _on]);
    await push.turnOff();
    expect(api.calls.last, _off);
    expect(phone.deleted, 1);
    expect(push.isOn, isFalse);
  });

  testWidgets('a phone that Firebase already knew keeps its identifier', (
    tester,
  ) async {
    phone.next = null;
    final failed = expectLater(push.turnOn(), throwsA(isA<TimeoutException>()));
    await tester.pump(const Duration(seconds: 9));
    await failed;
    expect(push.isOn, isFalse);

    phone.next = 'phone';
    await push.turnOn();
    phone.next = null;
    final again = push.refresh();
    await tester.pump(const Duration(seconds: 9));
    await again;
    expect(api.calls, [_on, _on]);

    phone.next = 'other';
    await push.refresh();
    expect(api.calls.last, 'PUT /api/v1/me/device {token: other}');
  });

  test('without permission or without the server they stay off', () async {
    phone.allowed = false;
    expect(await push.turnOn(), isFalse);
    phone.allowed = true;
    api.offline = true;
    await expectLater(push.turnOn(), throwsA(isA<AppFailure>()));
    expect(push.isOn, isFalse);
  });

  test('without network the phone still stops receiving', () async {
    await push.turnOn();
    api.offline = true;
    await push.refresh();
    await push.turnOff();
    expect(phone.deleted, 1);
    expect(push.isOn, isFalse);
  });

  Future<int Function()> open(WidgetTester tester) async {
    var opened = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          pushRepositoryProvider.overrideWithValue(push),
        ],
        child: MaterialApp(
          home: PushLink(
            onOpen: () => opened++,
            child: const Scaffold(body: PushChoice()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return () => opened;
  }

  testWidgets('they are turned on, opened, and end with the session', (
    tester,
  ) async {
    final opened = await open(tester);
    await tester.tap(find.text('Activar avisos'));
    await tester.pumpAndSettle();
    expect(find.text('Desactivar en este celular'), findsOneWidget);
    expect(api.calls, [_on]);

    phone.opening.add(null);
    await tester.pumpAndSettle();
    expect(opened(), 1);

    await ProviderScope.containerOf(
      tester.element(find.byType(PushChoice)),
    ).read(authControllerProvider.notifier).signOut();
    await tester.pumpAndSettle();
    expect(api.calls, [_on, _off]);
    expect(phone.deleted, 1);
  });

  testWidgets('says what to do when the phone does not allow them', (
    tester,
  ) async {
    phone.allowed = false;
    await open(tester);
    await tester.tap(find.text('Activar avisos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ajustes del celular'), findsOneWidget);
  });

  testWidgets('is not offered where it cannot work', (tester) async {
    phone.available = false;
    await open(tester);
    expect(find.byType(OutlinedButton), findsNothing);
  });
}
