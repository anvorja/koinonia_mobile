import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/core/config/app_config.dart';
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

/// Keeps what is asked, and answers as if the page had been closed.
class _AppAuth extends FlutterAppAuth {
  late AuthorizationTokenRequest asked;
  @override
  Future<AuthorizationTokenResponse> authorizeAndExchangeCode(
    AuthorizationTokenRequest request,
  ) {
    asked = request;
    throw FlutterAppAuthUserCancelledException(
      code: 'x',
      platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
    );
  }

  int closed = 0;
  @override
  Future<EndSessionResponse> endSession(EndSessionRequest request) async {
    closed++;
    return EndSessionResponse(null);
  }
}

/// The provider, or no connection at all.
class _Provider implements HttpClientAdapter {
  _Provider({this.offline = false});
  final bool offline;
  final asked = <String>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) throw Exception('offline');
    asked.add('${options.method} ${options.uri} ${options.data ?? ''}'.trim());
    return ResponseBody.fromString(
      options.method == 'GET'
          ? '{"revocation_endpoint":"https://id.test/revoke",'
                '"authorization_endpoint":"https://id.test/oauth2/authorize",'
                '"token_endpoint":"https://id.test/oauth2/token"}'
          : '',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Identity implements IdentityClient {
  final renewal = Completer<SessionTokens?>();
  int refreshes = 0;
  bool signOutFails = false;
  int signOuts = 0;
  int revoked = 0;
  @override
  Future<SessionTokens?> signIn({bool secondFactor = false}) async => null;
  SessionTokens? changed;
  @override
  Future<SessionTokens?> changePassword() async => changed;
  @override
  Future<SessionTokens?> refresh(SessionTokens tokens) {
    refreshes++;
    return renewal.future;
  }

  @override
  Future<void> revoke(SessionTokens tokens) async {
    revoked++;
    if (signOutFails) throw Exception('offline');
  }

  @override
  Future<void> signOut(SessionTokens tokens) async {
    signOuts++;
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

  test('each provider is asked for the second factor in its own way', () async {
    Future<AuthorizationTokenRequest> ask(
      String issuer, {
      required bool second,
    }) async {
      final appAuth = _AppAuth();
      final client = OidcIdentityClient(
        appAuth,
        AppConfig(
          backendUrl: 'https://koinonia.test',
          identityIssuer: issuer,
          identityClientId: 'app',
          mapUrl: 'https://koinonia.test',
        ),
        Dio(),
      );
      expect(await client.signIn(secondFactor: second), isNull);
      // AppAuth has its own fields for these, and on Android it closes the app
      // when they come among the additional parameters.
      expect(
        appAuth.asked.additionalParameters!.keys.toSet().intersection(const {
          'client_id',
          'code_challenge',
          'code_challenge_method',
          'display',
          'login_hint',
          'nonce',
          'prompt',
          'redirect_uri',
          'response_mode',
          'response_type',
          'scope',
          'state',
        }),
        isEmpty,
      );
      return appAuth.asked;
    }

    const cognito = 'https://cognito-idp.us-east-2.amazonaws.com/pool';
    const keycloak = 'https://id.koinonia.test/realms/koinonia';
    var asked = await ask(cognito, second: true);
    expect(asked.promptValues, ['login']);
    expect(asked.additionalParameters, {'lang': 'es'});
    asked = await ask(cognito, second: false);
    expect(asked.promptValues, ['login']);
    expect(asked.additionalParameters, {'lang': 'es'});
    asked = await ask(keycloak, second: true);
    expect(asked.promptValues, isNull);
    expect(asked.additionalParameters, {'acr_values': '2'});
    asked = await ask(keycloak, second: false);
    expect(asked.additionalParameters, isEmpty);
  });

  test('the page of the provider changes the password', () async {
    Future<AuthorizationTokenRequest> ask(String issuer) async {
      final appAuth = _AppAuth();
      final client = OidcIdentityClient(
        appAuth,
        AppConfig(
          backendUrl: 'https://koinonia.test',
          identityIssuer: issuer,
          identityClientId: 'app',
          mapUrl: 'https://koinonia.test',
        ),
        Dio()..httpClientAdapter = _Provider(),
      );
      expect(await client.changePassword(), isNull);
      return appAuth.asked;
    }

    final cognito = await ask(
      'https://cognito-idp.us-east-2.amazonaws.com/pool',
    );
    expect(cognito.issuer, isNull);
    expect(
      cognito.serviceConfiguration?.authorizationEndpoint,
      'https://id.test/forgotPassword',
    );
    expect(
      cognito.serviceConfiguration?.tokenEndpoint,
      'https://id.test/oauth2/token',
    );
    final keycloak = await ask('https://id.koinonia.test/realms/koinonia');
    expect(keycloak.additionalParameters, {'kc_action': 'UPDATE_PASSWORD'});
  });

  test('signing out ends the session in the provider too', () async {
    for (final offline in [false, true]) {
      final appAuth = _AppAuth();
      final provider = _Provider(offline: offline);
      await OidcIdentityClient(
        appAuth,
        const AppConfig(
          backendUrl: 'https://koinonia.test',
          identityIssuer: 'https://id.test/pool',
          identityClientId: 'app',
          mapUrl: 'https://koinonia.test',
        ),
        Dio()..httpClientAdapter = provider,
      ).signOut(_tokens('one'));
      expect(
        provider.asked,
        offline
            ? isEmpty
            : [
                'GET https://id.test/pool/.well-known/openid-configuration',
                'POST https://id.test/revoke '
                    '{token: refresh-one, client_id: app}',
              ],
      );
      // The page is closed even without a connection to the rest.
      expect(appAuth.closed, 1);
    }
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

  test('changing the password leaves only the new session', () async {
    final store = _Store(_tokens('old'));
    final session = manager(store);
    expect(await session.changePassword(), isFalse);
    expect(identity.signOuts, 1);
    expect(store.saved, isNull);
    identity.changed = _tokens('new');
    expect(await session.changePassword(), isTrue);
    expect(await session.current(), 'new');
  });

  test('expelling opens no page, and works without connection', () async {
    final store = _Store(_tokens('valid'));
    await manager(store).expel();
    expect(store.saved, isNull);
    expect((identity.revoked, identity.signOuts), (1, 0));
    identity.signOutFails = true;
    final other = _Store(_tokens('valid'));
    await manager(other).expel();
    expect(other.saved, isNull);
  });

  test('signing out works without connection', () async {
    identity.signOutFails = true;
    final store = _Store(_tokens('valid'));
    final session = manager(store);
    await session.signOut();
    expect(store.saved, isNull);
  });
}
