import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/controllers/auth_controller.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  static const _talents = 3;

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(authControllerProvider).value;
    final member = account?.communityAccess == true;
    final technical = account?.technical ?? false;
    // The community appears once the church has verified the account, and never
    // for the one that only runs the platform.
    final branches = [
      0,
      for (final each in [1, 2])
        if (!technical || shell.currentIndex == each) each,
      if (member || shell.currentIndex == _talents) _talents,
      4,
    ];
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            // Without this, Android draws its own light scrim over the dark theme.
            systemNavigationBarContrastEnforced: false,
            // The presets keep light buttons, invisible over a light bar.
            systemNavigationBarIconBrightness: dark
                ? Brightness.light
                : Brightness.dark,
          ),
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: branches.indexOf(shell.currentIndex),
          onDestinationSelected: (index) => shell.goBranch(
            branches[index],
            initialLocation: branches[index] == shell.currentIndex,
          ),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            // On narrow phones the name takes two lines, centered.
            if (branches.contains(1))
              const DefaultTextStyle(
                style: TextStyle(),
                textAlign: TextAlign.center,
                child: NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Primeros Pasos',
                ),
              ),
            if (branches.contains(2))
              const NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Agenda',
              ),
            if (branches.contains(_talents))
              const NavigationDestination(
                icon: Icon(Icons.handshake_outlined),
                selectedIcon: Icon(Icons.handshake),
                label: 'Talentos',
              ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
