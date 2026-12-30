import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/welcome/domain/entities/church.dart';
import 'package:koinonia_mobile/features/welcome/domain/entities/welcome_content.dart';
import 'package:koinonia_mobile/features/welcome/domain/repositories/welcome_repository.dart';
import 'package:koinonia_mobile/features/welcome/presentation/pages/welcome_page.dart';
import 'package:koinonia_mobile/features/welcome/presentation/providers/welcome_providers.dart';

class _Auth implements AuthRepository {
  _Auth(this.role);

  final String? role;

  @override
  Future<bool> hasSession() async => role != null;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<String?> email() async => null;
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Rosa',
    'code': '00000011',
    'communityAccess': true,
    'roles': [role],
  });
}

class _Welcome implements WelcomeRepository {
  @override
  Future<List<WelcomeContent>> contents() async => const [];
  @override
  Future<Church> church() async => Church.fromJson(const {
    'phone': '(602) 883 1196',
    'whatsapp': '+57 318 707 0519',
    'email': 'iglesia@ejemplo.test',
    'website': 'https://pibcali.com/',
    'networks': [
      {'name': 'Instagram', 'link': 'https://www.instagram.com/pibcali'},
    ],
    'pastor': 'Richard E. Rodríguez',
    'schedule': [
      {
        'day': 'Domingo',
        'meetings': [
          {'name': 'Culto unido', 'time': '10:30 a. m.'},
        ],
      },
    ],
    'principles': [
      {
        'kind': 'Bíblico',
        'title': 'La autoridad de la Biblia',
        'verse': '2 Timoteo 3:15-16',
        'text': 'Es nuestra última regla de fe y práctica.',
      },
    ],
  });
  @override
  Future<String?> groupLink() async => 'https://chat.whatsapp.com/invitacion';
}

Future<void> _open(WidgetTester tester, String? role) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_Auth(role)),
        welcomeRepositoryProvider.overrideWithValue(_Welcome()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: WelcomePage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('says when it meets, how to reach it and what it believes', (
    tester,
  ) async {
    await _open(tester, null);
    expect(find.text('Culto unido'), findsOneWidget);
    expect(find.text('10:30 a. m.'), findsOneWidget);
    expect(find.text('(602) 883 1196'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('Pedir entrar al grupo'), findsNothing);
    await tester.tap(find.text('La autoridad de la Biblia'));
    await tester.pumpAndSettle();
    expect(
      find.text('Es nuestra última regla de fe y práctica.'),
      findsOneWidget,
    );
  });

  for (final (role, shown) in [('PASTOR', true), ('SUPER_ADMIN', false)]) {
    testWidgets('group and pastor are ${shown ? '' : 'not '}for $role', (
      tester,
    ) async {
      await _open(tester, role);
      expect(
        find.text('Pedir entrar al grupo'),
        shown ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Escribir a los pastores'),
        shown ? findsOneWidget : findsNothing,
      );
    });
  }
}
