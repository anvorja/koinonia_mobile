import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/core/error/app_failure.dart';
import 'package:koinonia_mobile/features/auth/data/datasources/identity_client.dart';
import 'package:koinonia_mobile/features/auth/data/datasources/session_manager.dart';
import 'package:koinonia_mobile/features/auth/data/datasources/token_store.dart';

final _now = DateTime.utc(2026, 1, 1, 12);

SessionTokens _tokens(String access, {int minutes = 5}) => SessionTokens(
  access: access,
  expiresAt: _now.add(Duration(minutes: minutes)),
  refresh: 'refresh-$access',
);

class _Store implements TokenStore {
  _Store([this.saved]);
  SessionTokens? saved;
  @override
  Future<SessionTokens?> read() async => saved;
  @override
  Future<void> write(SessionTokens tokens) async => saved = tokens;
  @override
  Future<void> clear() async => saved = null;
}

class _Identity implements IdentityClient {
  final renewal = Completer<SessionTokens?>();
  int refreshes = 0;
  bool signOutFails = false;
  @override
  Future<SessionTokens?> signIn({bool secondFactor = false}) async => null;
  @override
  Future<SessionTokens?> refresh(SessionTokens tokens) {
    refreshes++;
    return renewal.future;
  }

  @override
  Future<void> signOut(SessionTokens tokens) async {
    if (signOutFails) throw Exception('offline');
  }
}

void main() {
  test('the email comes from what the provider says, if it can be read', () {
    String? email(String? identity) =>
        SessionTokens(access: 'a', expiresAt: _now, identity: identity).email;
    String token(String claims) =>
        'h.${base64Url.encode(utf8.encode(claims)).replaceAll('=', '')}.s';
    expect(email(token('{"email":"ana@ejemplo.test"}')), 'ana@ejemplo.test');
    expect(email(token('{"sub":"1"}')), isNull);
    expect(email(token('nada')), isNull);
    expect(email('h.%.s'), isNull);
    expect(email(null), isNull);
  });

  test('each provider is asked for the second factor in its own way', () {
    Map<String, String> ask({required bool cognito, required bool second}) =>
        OidcIdentityClient.signInParameters(
          cognito: cognito,
          secondFactor: second,
        );
    expect(ask(cognito: false, second: false), isEmpty);
    expect(ask(cognito: false, second: true), {'acr_values': '2'});
    expect(ask(cognito: true, second: false), {'lang': 'es'});
    expect(ask(cognito: true, second: true), {'lang': 'es', 'prompt': 'login'});
  });

  late _Identity identity;
  setUp(() => identity = _Identity());
  SessionManager manager(_Store store) =>
      SessionManager(store, identity, now: () => _now);

  test('simultaneous requests share one renewal', () async {
    final store = _Store(_tokens('old', minutes: 0));
    final session = manager(store);
    final results = Future.wait([session.current(), session.current()]);
    await pumpEventQueue();
    identity.renewal.complete(_tokens('new'));
    expect(await results, ['new', 'new']);
    expect(identity.refreshes, 1);
    expect(store.saved?.access, 'new');
  });

  test('a finished session leaves the person as a visitor', () async {
    final store = _Store(_tokens('old', minutes: 0));
    identity.renewal.complete(null);
    final session = manager(store);
    expect(await session.current(), isNull);
    expect(await session.hasSession(), isFalse);
    expect(store.saved, isNull);
  });

  test('losing the connection does not close the session', () async {
    final store = _Store(_tokens('old', minutes: 0));
    final session = manager(store);
    final expected = expectLater(session.current(), throwsA(isA<AppFailure>()));
    await pumpEventQueue();
    identity.renewal.completeError(const AppFailure.offline());
    await expected;
    expect(await session.hasSession(), isTrue);
  });

  test('signing out wins over a renewal in progress', () async {
    final store = _Store(_tokens('old', minutes: 0));
    final session = manager(store);
    final pending = session.current();
    await pumpEventQueue();
    await session.signOut();
    identity.renewal.complete(_tokens('new'));
    expect(await pending, isNull);
    expect(store.saved, isNull);
  });

  test('signing out works without connection', () async {
    identity.signOutFails = true;
    final store = _Store(_tokens('valid'));
    final session = manager(store);
    await session.signOut();
    expect(store.saved, isNull);
  });
}
