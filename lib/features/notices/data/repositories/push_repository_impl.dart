import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/repositories/push_repository.dart';
import '../datasources/phone_push.dart';

class PushRepositoryImpl implements PushRepository {
  const PushRepositoryImpl(this._phone, this._api, this._preferences);

  static const _key = 'koinonia.push';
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
    await _register(await _phone.token());
    await _preferences.setBool(_key, true);
    return true;
  }

  @override
  Future<void> turnOff() async {
    if (!isOn) return;
    await _preferences.remove(_key);
    if (!await _phone.start()) return;
    await _quietly(() async {
      final token = await _phone.token();
      if (token != null) {
        await _api.post<Object?>('$_device/removal', {'token': token});
      }
    });
    // Even if the server did not hear it, this identifier stops working.
    await _quietly(_phone.deleteToken);
  }

  @override
  Future<void> refresh() async {
    if (!isOn || !await _phone.start()) return;
    await _quietly(() async => _register(await _phone.token()));
  }

  @override
  Stream<void> get arrivals => _phone.arrivals;

  @override
  Stream<void> get openings => _phone.openings;

  Future<void> _register(String? token) async {
    if (token != null) await _api.put<Object?>(_device, {'token': token});
  }

  static Future<void> _quietly(Future<void> Function() work) async {
    try {
      await work().timeout(_patience);
    } on Exception {
      // The next start tries again.
    }
  }
}
