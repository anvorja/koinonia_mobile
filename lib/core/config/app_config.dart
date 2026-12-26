import 'package:flutter/foundation.dart';

/// Addresses given at build time with `--dart-define`. No secrets here.
class AppConfig {
  const AppConfig({
    required this.backendUrl,
    required this.identityIssuer,
    required this.identityClientId,
  });

  factory AppConfig.fromEnvironment() {
    const backend = String.fromEnvironment('BACKEND_URL');
    const issuer = String.fromEnvironment('IDENTITY_ISSUER');
    const client = String.fromEnvironment('IDENTITY_CLIENT_ID');
    if (backend.isEmpty || issuer.isEmpty || client.isEmpty) {
      throw StateError(
        'Missing BACKEND_URL, IDENTITY_ISSUER or IDENTITY_CLIENT_ID. '
        'Run the app with scripts/run-phone.sh',
      );
    }
    if (!kDebugMode &&
        !(backend.startsWith('https://') && issuer.startsWith('https://'))) {
      throw StateError('Only https addresses are allowed outside debug');
    }
    return const AppConfig(
      backendUrl: backend,
      identityIssuer: issuer,
      identityClientId: client,
    );
  }

  final String backendUrl;
  final String identityIssuer;
  final String identityClientId;

  /// Cognito and Keycloak ask for the same things with other names.
  bool get usesCognito =>
      Uri.parse(identityIssuer).host.startsWith('cognito-idp.');

  bool get allowInsecureIdentity =>
      kDebugMode && identityIssuer.startsWith('http://');
}
