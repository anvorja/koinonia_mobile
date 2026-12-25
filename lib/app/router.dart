import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/agenda/presentation/pages/agenda_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/welcome/presentation/pages/welcome_page.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  StatefulShellBranch branch(String path, Widget page) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => page)],
  );
  final router = GoRouter(
    initialLocation: '/inicio',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch('/inicio', const HomePage()),
          branch('/primeros-pasos', const WelcomePage()),
          branch('/agenda', const AgendaPage()),
          branch('/perfil', const ProfilePage()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
