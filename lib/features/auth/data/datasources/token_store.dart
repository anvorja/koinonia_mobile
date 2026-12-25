import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionTokens {
  const SessionTokens({
    required this.access,
    required this.expiresAt,
    this.refresh,
    this.identity,
  });

  final String access;
  final DateTime expiresAt;
  final String? refresh;
  final String? identity;
}

abstract interface class TokenStore {
  Future<SessionTokens?> read();
  Future<void> write(SessionTokens tokens);
  Future<void> clear();
}

/// Tokens encrypted with a key kept by the phone (Keystore or Keychain).
class SecureTokenStore implements TokenStore {
  const SecureTokenStore(this._storage);

  static const _key = 'koinonia.session';
  final FlutterSecureStorage _storage;

  @override
  Future<SessionTokens?> read() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null) return null;
      final json = jsonDecode(saved) as Map<String, dynamic>;
      return SessionTokens(
        access: json['access'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        refresh: json['refresh'] as String?,
        identity: json['identity'] as String?,
      );
    } on PlatformException {
      // The phone can no longer open the data: signing in again fixes it.
      await clear();
      return null;
    } on FormatException {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(SessionTokens tokens) => _storage.write(
    key: _key,
    value: jsonEncode({
      'access': tokens.access,
      'expiresAt': tokens.expiresAt.toIso8601String(),
      'refresh': tokens.refresh,
      'identity': tokens.identity,
    }),
  );

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
