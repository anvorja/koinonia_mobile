import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_failure.dart';
import 'token_store.dart';

/// Everything that depends on the identity provider lives here.
abstract interface class IdentityClient {
  /// Null when the person closed the sign in page. With [secondFactor] the
  /// provider also asks for a code, or helps to set it up.
  Future<SessionTokens?> signIn({bool secondFactor = false});

  /// The page of the provider that changes the password. Coming back is signing
  /// in; null when the person closed it.
  Future<SessionTokens?> changePassword();

  /// Null when the provider says the session is over.
  Future<SessionTokens?> refresh(SessionTokens tokens);

  Future<void> signOut(SessionTokens tokens);

  /// A copy of the session stops working. Nothing is shown.
  Future<void> revoke(SessionTokens tokens);
}

/// Opens the system browser with PKCE: the app never sees the password.
///
/// Cognito always asks for the second factor of who has one, and fails when a
/// level is requested for who has none: there, signing in again is enough.
class OidcIdentityClient implements IdentityClient {
  const OidcIdentityClient(this._appAuth, this._config, this._http);

  static const _redirect = 'com.koinonia.app:/oauthredirect';
  static const _afterSignOut = 'com.koinonia.app:/signedout';
  static const _scopes = ['openid'];

  final FlutterAppAuth _appAuth;
  final AppConfig _config;
  final Dio _http;

  @override
  Future<SessionTokens?> signIn({bool secondFactor = false}) => _enter(
    AuthorizationTokenRequest(
      _config.identityClientId,
      _redirect,
      issuer: _config.identityIssuer,
      scopes: _scopes,
      // Cognito remembers for an hour who was in this browser, and would let
      // them in without the password. Among the additional parameters, Android
      // closes the app.
      promptValues: _config.usesCognito ? const ['login'] : null,
      additionalParameters: {
        if (_config.usesCognito) 'lang': 'es',
        if (!_config.usesCognito && secondFactor) 'acr_values': '2',
      },
      allowInsecureConnections: _config.allowInsecureIdentity,
    ),
  );

  @override
  Future<SessionTokens?> changePassword() async {
    if (!_config.usesCognito) {
      return _enter(
        AuthorizationTokenRequest(
          _config.identityClientId,
          _redirect,
          issuer: _config.identityIssuer,
          scopes: _scopes,
          additionalParameters: const {'kc_action': 'UPDATE_PASSWORD'},
          allowInsecureConnections: _config.allowInsecureIdentity,
        ),
      );
    }
    final Map<String, dynamic> about;
    try {
      about = await _about();
    } on DioException {
      throw const AppFailure.offline();
    }
    return _enter(
      AuthorizationTokenRequest(
        _config.identityClientId,
        _redirect,
        serviceConfiguration: AuthorizationServiceConfiguration(
          // The same page as signing in, with another path.
          authorizationEndpoint: Uri.parse(
            about['authorization_endpoint'] as String,
          ).replace(path: '/forgotPassword').toString(),
          tokenEndpoint: about['token_endpoint'] as String,
        ),
        scopes: _scopes,
        additionalParameters: const {'lang': 'es'},
      ),
    );
  }

  Future<Map<String, dynamic>> _about() async {
    final answer = await _http.get<Map<String, dynamic>>(
      '${_config.identityIssuer}/.well-known/openid-configuration',
    );
    return answer.data ?? const {};
  }

  Future<SessionTokens?> _enter(AuthorizationTokenRequest request) async {
    try {
      return _tokens(await _appAuth.authorizeAndExchangeCode(request));
    } on FlutterAppAuthUserCancelledException {
      return null;
    } on PlatformException {
      throw const AppFailure(
        status: -1,
        code: 'SIGN_IN_FAILED',
        message: 'No pudimos completar el ingreso. Inténtalo de nuevo.',
      );
    }
  }

  @override
  Future<SessionTokens?> refresh(SessionTokens tokens) async {
    if (tokens.refresh == null) return null;
    try {
      return _tokens(
        await _appAuth.token(
          TokenRequest(
            _config.identityClientId,
            _redirect,
            issuer: _config.identityIssuer,
            refreshToken: tokens.refresh,
            scopes: _scopes,
            allowInsecureConnections: _config.allowInsecureIdentity,
          ),
        ),
        previous: tokens,
      );
    } on FlutterAppAuthPlatformException catch (error) {
      if (error.platformErrorDetails.error ==
          FlutterAppAuthOAuthError.invalidGrant) {
        return null;
      }
      throw const AppFailure.offline();
    } on PlatformException {
      throw const AppFailure.offline();
    }
  }

  @override
  Future<void> signOut(SessionTokens tokens) async {
    // First what matters: a copy of the session must stop working. Closing the
    // page of the provider only makes it forget who was there.
    try {
      await revoke(tokens);
    } on Exception {
      // Without a connection it still ends on this phone.
    }
    await _appAuth.endSession(
      EndSessionRequest(
        idTokenHint: tokens.identity,
        postLogoutRedirectUrl: _afterSignOut,
        issuer: _config.identityIssuer,
        allowInsecureConnections: _config.allowInsecureIdentity,
        additionalParameters: _config.usesCognito
            ? {
                'client_id': _config.identityClientId,
                'logout_uri': _afterSignOut,
              }
            : null,
      ),
    );
  }

  @override
  Future<void> revoke(SessionTokens tokens) async {
    final refresh = tokens.refresh;
    if (refresh == null) return;
    final address = (await _about())['revocation_endpoint'];
    if (address is! String) return;
    await _http.post<void>(
      address,
      data: {'token': refresh, 'client_id': _config.identityClientId},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  static SessionTokens _tokens(
    TokenResponse response, {
    SessionTokens? previous,
  }) {
    final access = response.accessToken;
    if (access == null) throw const AppFailure.unexpected();
    return SessionTokens(
      access: access,
      expiresAt: response.accessTokenExpirationDateTime ?? DateTime.now(),
      refresh: response.refreshToken ?? previous?.refresh,
      identity: response.idToken ?? previous?.identity,
    );
  }
}
