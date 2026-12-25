import 'package:flutter/foundation.dart';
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

  /// Null when the provider says the session is over.
  Future<SessionTokens?> refresh(SessionTokens tokens);

  Future<void> signOut(SessionTokens tokens);
}

/// Opens the system browser with PKCE: the app never sees the password.
class OidcIdentityClient implements IdentityClient {
  const OidcIdentityClient(this._appAuth, this._config);

  static const _redirect = 'com.koinonia.app:/oauthredirect';
  static const _afterSignOut = 'com.koinonia.app:/signedout';
  static const _scopes = ['openid'];

  final FlutterAppAuth _appAuth;
  final AppConfig _config;

  @override
  Future<SessionTokens?> signIn({bool secondFactor = false}) async {
    try {
      return _tokens(
        await _appAuth.authorizeAndExchangeCode(
          AuthorizationTokenRequest(
            _config.identityClientId,
            _redirect,
            issuer: _config.identityIssuer,
            scopes: _scopes,
            additionalParameters: signInParameters(
              cognito: _config.usesCognito,
              secondFactor: secondFactor,
            ),
            allowInsecureConnections: _config.allowInsecureIdentity,
          ),
        ),
      );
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
  Future<void> signOut(SessionTokens tokens) => _appAuth.endSession(
    EndSessionRequest(
      idTokenHint: tokens.identity,
      postLogoutRedirectUrl: _afterSignOut,
      issuer: _config.identityIssuer,
      allowInsecureConnections: _config.allowInsecureIdentity,
      additionalParameters: _config.usesCognito
          ? {'client_id': _config.identityClientId, 'logout_uri': _afterSignOut}
          : null,
    ),
  );

  /// Cognito always asks for the second factor of who has one, and fails when
  /// a level is requested for who has none: there, signing in again is enough.
  @visibleForTesting
  static Map<String, String> signInParameters({
    required bool cognito,
    required bool secondFactor,
  }) => {
    if (cognito) 'lang': 'es',
    if (cognito && secondFactor) 'prompt': 'login',
    if (!cognito && secondFactor) 'acr_values': '2',
  };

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
