import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/repositories/push_repository.dart';
import '../datasources/phone_push.dart';

class PushRepositoryImpl implements PushRepository {
  const PushRepositoryImpl(this._phone, this._api, this._preferences);

  static const _key = 'koinonia.push';
  static const _phoneKey = 'koinonia.push.phone';
  static const _device = '/api/v1/me/device';
  static const _patience = Duration(seconds: 4);

  final PhonePush _phone;
  final ApiClient _api;
  final SharedPreferencesWithCache _preferences;

  @override
  Future<bool> isAvailable() => _phone.start();

  @override
  bool get isOn => _preferences.getBool(_key) ?? false;

  @override
  Future<bool> turnOn() async {
    if (!await _phone.start() || !await _phone.askPermission()) return false;
    await _register();
    await _preferences.setBool(_key, true);
    return true;
  }

  @override
  Future<void> turnOff() async {
    if (!isOn) return;
    await _preferences.remove(_key);
    if (!await _phone.start()) return;
    await _quietly(() async {
      final known = _preferences.getString(_phoneKey);
      if (known != null) {
        await _api.post<Object?>('$_device/removal', {'token': known});
      }
    });
    await _preferences.remove(_phoneKey);
    // Even if the server did not hear it, this identifier stops working.
    await _quietly(_phone.unregister);
  }

  @override
  Future<void> refresh() async {
    if (!isOn || !await _phone.start()) return;
    await _quietly(_register, patience: _patience * 3);
  }

  @override
  Stream<void> get arrivals => _phone.arrivals;

  @override
  Stream<void> get openings => _phone.openings;

  /// Firebase does not always repeat the identifier of a phone it already
  /// knew, so the last one is kept.
  Future<void> _register() async {
    final known = _preferences.getString(_phoneKey);
    final answer = _phone.identifiers
        .map<String?>((each) => each)
        .firstWhere((_) => true, orElse: () => known)
        .timeout(_patience * 2, onTimeout: () => known);
    await _phone.register();
    final identifier = await answer;
    if (identifier == null) throw TimeoutException('Firebase');
    await _preferences.setString(_phoneKey, identifier);
    await _api.put<Object?>(_device, {'token': identifier});
  }

  static Future<void> _quietly(
    Future<void> Function() work, {
    Duration patience = _patience,
  }) async {
    try {
      await work().timeout(patience);
    } on Exception {
      // The next start tries again.
    }
  }
}
