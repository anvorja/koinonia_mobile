import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/theme_preference.dart';
import '../../domain/repositories/theme_repository.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl(this._preferences);

  static const _key = 'koinonia.theme';
  final SharedPreferencesWithCache _preferences;

  @override
  ThemePreference read() =>
      ThemePreference.values.asNameMap()[_preferences.getString(_key)] ??
      ThemePreference.system;

  @override
  Future<void> save(ThemePreference preference) =>
      preference == ThemePreference.system
      ? _preferences.remove(_key)
      : _preferences.setString(_key, preference.name);
}
