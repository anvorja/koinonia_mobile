/// Notices when the fingerprints, the faces or the lock of this phone are not
/// the ones of when the person signed in. Whoever can add their own finger
/// would open what the phone protects.
///
/// Neither Android nor iPhone tell an app that only the PIN changed.
abstract interface class LockGuard {
  /// The ones of now are the good ones: the person has just signed in.
  Future<void> remember();

  /// False as well when it cannot be known: a phone that fails to answer does
  /// not take anybody out.
  Future<bool> changed();

  Future<void> forget();
}
