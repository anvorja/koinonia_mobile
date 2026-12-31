import '../../../../core/network/access_tokens.dart';
import 'identity_client.dart';
import 'token_store.dart';

/// Owns the session of this phone.
///
/// The provider accepts each refresh token once, so simultaneous requests
/// share a single renewal.
class SessionManager implements AccessTokens {
  SessionManager(this._store, this._identity, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _margin = Duration(seconds: 30);

  final TokenStore _store;
  final IdentityClient _identity;
  final DateTime Function() _now;

  SessionTokens? _tokens;
  Future<void>? _loading;
  Future<String?>? _renewing;
  int _generation = 0;

  Future<void> _load() => _loading ??= _store.read().then((saved) {
    _tokens ??= saved;
  });

  Future<bool> hasSession() async {
    await _load();
    return _tokens != null;
  }

  Future<String?> email() async {
    await _load();
    return _tokens?.email;
  }

  @override
  Future<String?> current() async {
    await _load();
    final tokens = _tokens;
    if (tokens == null) return null;
    return tokens.expiresAt.isAfter(_now().add(_margin))
        ? tokens.access
        : renew(tokens.access);
  }

  @override
  Future<String?> renew(String rejected) {
    final tokens = _tokens;
    if (tokens == null) return Future.value();
    if (tokens.access != rejected) return Future.value(tokens.access);
    return _renewing ??= _renew(tokens).whenComplete(() => _renewing = null);
  }

  Future<String?> _renew(SessionTokens tokens) async {
    final generation = _generation;
    final renewed = await _identity.refresh(tokens);
    // Someone signed out or in meanwhile: that decision wins.
    if (generation != _generation) return _tokens?.access;
    await _save(renewed);
    return renewed?.access;
  }

  Future<bool> signIn({bool secondFactor = false}) async {
    await _load();
    return _enter(await _identity.signIn(secondFactor: secondFactor));
  }

  /// The session is already over in the provider.
  Future<bool> changePassword() async {
    // The browser of the phone would still remember them, and the page of the
    // password refuses who has a session that was closed.
    await signOut();
    return _enter(await _identity.changePassword());
  }

  Future<bool> _enter(SessionTokens? tokens) async {
    if (tokens == null) return false;
    _generation++;
    await _save(tokens);
    return true;
  }

  Future<void> signOut() async {
    await _load();
    final tokens = _tokens;
    _generation++;
    await _save(null);
    if (tokens == null) return;
    try {
      await _identity.signOut(tokens);
    } on Exception {
      // This phone is already signed out; the provider's page is best effort.
    }
  }

  /// As [signOut], without the page of the provider.
  Future<void> expel() async {
    await _load();
    final tokens = _tokens;
    _generation++;
    await _save(null);
    if (tokens == null) return;
    try {
      await _identity.revoke(tokens);
    } on Exception {
      // Without a connection it still ends on this phone.
    }
  }

  Future<void> _save(SessionTokens? tokens) {
    _tokens = tokens;
    return tokens == null ? _store.clear() : _store.write(tokens);
  }
}
