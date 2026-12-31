import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/auth/presentation/widgets/watch_notice.dart';
import 'package:koinonia_mobile/features/talents/presentation/widgets/members_only.dart';

class _Auth implements AuthRepository {
  const _Auth(this.account);
  final Map<String, dynamic> account;
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<Account> fetchAccount() async => Account.fromJson(account);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// The gate of every section, for each kind of account.
void main() {
  Future<void> show(
    WidgetTester tester, {
    required List<String> roles,
    bool community = false,
    bool secondFactorNeeded = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            _Auth({
              'displayName': 'Alguien',
              'code': '00000013',
              'communityAccess': community,
              'secondFactorNeeded': secondFactorNeeded,
              'roles': roles,
            }),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Column(
              children: [
                WatchNotice(),
                Expanded(
                  child: MembersOnly(watched: true, child: Text('sección')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('el superadministrador abre la sección y sabe para qué', (
    tester,
  ) async {
    await show(tester, roles: ['SUPER_ADMIN']);
    expect(find.text('sección'), findsOneWidget);
    expect(find.textContaining('sin participar'), findsOneWidget);
  });

  testWidgets('sin el segundo factor todavía no', (tester) async {
    await show(tester, roles: ['SUPER_ADMIN'], secondFactorNeeded: true);
    expect(find.text('sección'), findsNothing);
  });

  testWidgets('a la comunidad no le cambia nada', (tester) async {
    await show(tester, roles: [], community: true);
    expect(find.text('sección'), findsOneWidget);
    expect(find.textContaining('sin participar'), findsNothing);
  });

  testWidgets('quien no está verificado sigue afuera', (tester) async {
    await show(tester, roles: []);
    expect(find.text('sección'), findsNothing);
  });
}
