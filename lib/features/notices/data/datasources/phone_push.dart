import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// What the phone does, apart from what the person chose.
abstract interface class PhonePush {
  Future<bool> start();

  Future<bool> askPermission();

  Future<String?> token();

  Future<void> deleteToken();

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
  Future<String?> token() => _messaging.getToken();

  @override
  Future<void> deleteToken() => _messaging.deleteToken();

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
