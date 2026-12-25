import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/theme_preference.dart';
import '../providers/profile_providers.dart';

final themeControllerProvider =
    NotifierProvider<ThemeController, ThemePreference>(ThemeController.new);

class ThemeController extends Notifier<ThemePreference> {
  @override
  ThemePreference build() => ref.watch(themeRepositoryProvider).read();

  Future<void> select(ThemePreference preference) {
    state = preference;
    return ref.read(themeRepositoryProvider).save(preference);
  }
}
