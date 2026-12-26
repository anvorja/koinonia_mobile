import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// What the phone does, apart from what the person chose.
abstract interface class PhonePush {
  Future<bool> start();

  Future<bool> askPermission();

  /// Firebase answers in [identifiers]. Without this it knows nothing of the
  /// phone, and it has to be repeated every time the app opens.
  Future<void> register();

  Future<void> unregister();

  /// Listen before [register]. Only after [start] said yes.
  Stream<String> get identifiers;

  Stream<void> get arrivals;

  Stream<void> get openings;
}

/// Firebase starts only when it is needed. Without its file of the project,
/// as in the builds of GitHub, it stays off and the app works all the same.
class FirebasePhonePush implements PhonePush {
  late final Future<bool> _started = _start();

  static Future<bool> _start() async {
    try {
      await Firebase.initializeApp();
      return true;
    } on Exception {
      return false;
    }
  }

  static FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<bool> start() => _started;

  @override
  Future<bool> askPermission() async =>
      (await _messaging.requestPermission()).authorizationStatus ==
      AuthorizationStatus.authorized;

  @override
  Future<void> register() => _messaging.register();

  @override
  Future<void> unregister() => _messaging.unregister();

  @override
  Stream<String> get identifiers => _messaging.onRegistered;

  @override
  Stream<void> get arrivals async* {
    if (await _started) yield* FirebaseMessaging.onMessage;
  }

  @override
  Stream<void> get openings async* {
    if (!await _started) return;
    // The tap that opened the app.
    if (await _messaging.getInitialMessage() != null) yield null;
    yield* FirebaseMessaging.onMessageOpenedApp;
  }
}
