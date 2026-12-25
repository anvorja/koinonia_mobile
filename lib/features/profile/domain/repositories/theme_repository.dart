import '../entities/theme_preference.dart';

/// Kept only in this phone; it is never sent to the account.
abstract interface class ThemeRepository {
  ThemePreference read();
  Future<void> save(ThemePreference preference);
}
