import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/koinonia_app.dart';
import 'app/start_gate.dart';
import 'core/error/app_failure.dart';
import 'core/network/network_providers.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/profile/presentation/providers/profile_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'DM Sans',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  runApp(const StartGate(prepare: _prepare));
}

Future<Widget> _prepare() async {
  await initializeDateFormatting('es_CO');
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  return ProviderScope(
    retry: retryHealable,
    overrides: [
      preferencesProvider.overrideWithValue(preferences),
      accessTokensProvider.overrideWith(
        (ref) => ref.watch(sessionManagerProvider),
      ),
    ],
    child: const KoinoniaApp(),
  );
}

/// Repeats at most twice, and only what can heal by itself.
Duration? retryHealable(int count, Object error) =>
    count < 2 && error is AppFailure && error.canRetry
    ? Duration(milliseconds: 500 * (count + 1))
    : null;
