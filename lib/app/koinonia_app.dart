import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/notices/presentation/widgets/push_link.dart';
import '../features/profile/domain/entities/theme_preference.dart';
import '../features/profile/presentation/controllers/theme_controller.dart';
import 'router.dart';

class KoinoniaApp extends ConsumerWidget {
  const KoinoniaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Koinonía',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: switch (ref.watch(themeControllerProvider)) {
      ThemePreference.system => ThemeMode.system,
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
    },
    locale: const Locale('es', 'CO'),
    supportedLocales: const [Locale('es', 'CO'), Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: ref.watch(routerProvider),
    builder: (_, child) => PushLink(
      onOpen: () => ref.read(routerProvider).go('/inicio/avisos'),
      child: child!,
    ),
  );
}
