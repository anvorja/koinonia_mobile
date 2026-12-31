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
import 'package:koinonia_mobile/features/welcome/presentation/widgets/office_notice.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  _Auth(this.role);

  final String? role;

  @override
  Future<bool> hasSession() async => role != null;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> expel() async {}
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
    'about': [
      {'title': 'Historia', 'text': 'En la ciudad desde 1948.'},
    ],
    'office': {
      'hours': [
        {'days': 'Lunes a viernes', 'time': '8:00 a. m. a 12:00 p. m.'},
      ],
      'closures': [
        {
          'text': 'La secretaría no atiende del 5 al 12 de enero de 2099.',
          'reason': 'Vacaciones',
          'near': true,
        },
        {
          'text': 'La secretaría no atiende el lunes 6 de julio de 2099.',
          'reason': '',
          'near': false,
        },
      ],
      'closed': false,
    },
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

Future<void> _open(
  WidgetTester tester,
  String? role, {
  Widget page = const WelcomePage(),
}) async {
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
        home: Scaffold(body: page),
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
    expect(find.text('Lunes a viernes'), findsOneWidget);
    expect(find.textContaining('6 de julio'), findsOneWidget);
    expect(find.text('En la ciudad desde 1948.'), findsOneWidget);
    await tester.tap(find.text('La autoridad de la Biblia'));
    await tester.pumpAndSettle();
    expect(
      find.text('Es nuestra última regla de fe y práctica.'),
      findsOneWidget,
    );
  });

  testWidgets('tells at home only the closures that are near', (tester) async {
    await _open(tester, null, page: const OfficeNotice());
    expect(find.textContaining('5 al 12 de enero'), findsOneWidget);
    expect(find.text('Vacaciones'), findsOneWidget);
    expect(find.textContaining('6 de julio'), findsNothing);
  });

  test('reads what an older server says', () {
    final church = Church.fromJson(const {
      'phone': '',
      'whatsapp': '',
      'email': '',
      'website': '',
      'networks': <dynamic>[],
      'pastor': '',
      'schedule': <dynamic>[],
      'principles': <dynamic>[],
    });
    expect(church.about, isEmpty);
    expect(church.hours, isEmpty);
    expect(church.closures, isEmpty);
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
