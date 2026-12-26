/// Notices that reach this phone, also while the app is closed.
abstract interface class PushRepository {
  /// False when this version cannot receive them. The list works all the same.
  Future<bool> isAvailable();

  /// What the person chose on this phone. Nothing is on until they say so.
  bool get isOn;

  /// False when the phone does not let the app show notices.
  Future<bool> turnOn();

  /// Never fails: signing out cannot wait for the network.
  Future<void> turnOff();

  /// Tells the server the current identifier of the phone, which may change.
  Future<void> refresh();

  /// One arrived while the app was in front, so the phone did not show it.
  Stream<void> get arrivals;

  /// The person tapped one.
  Stream<void> get openings;
}
