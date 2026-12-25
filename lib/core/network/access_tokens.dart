/// Gives the network layer a token without knowing how people sign in.
abstract interface class AccessTokens {
  /// A usable token, or null when nobody is signed in.
  Future<String?> current();

  /// A new token after the server refused [rejected]; null if the session ended.
  Future<String?> renew(String rejected);
}
