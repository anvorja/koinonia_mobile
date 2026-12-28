enum Unlock {
  done,

  /// The person left the question of the phone without answering.
  refused,

  /// The phone has neither fingerprint nor PIN.
  missing,
}

/// The fingerprint, face or PIN with which the owner opens this phone.
abstract interface class PhoneLock {
  Future<Unlock> ask();
}
