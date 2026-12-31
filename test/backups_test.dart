import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/backups/domain/entities/backup_event.dart';
import 'package:koinonia_mobile/features/backups/domain/repositories/backups_repository.dart';
import 'package:koinonia_mobile/features/backups/presentation/pages/backups_page.dart';
import 'package:koinonia_mobile/features/backups/presentation/providers/backups_providers.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';

class _Auth implements AuthRepository {
  const _Auth(this.role);
  final String role;
  @override
  Future<bool> hasSession() async => true;
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Alguien',
    'code': '00000013',
    'communityAccess': false,
    'roles': [role],
  });
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

class _Backups implements BackupsRepository {
  @override
  Future<List<BackupEvent>> events() async => [
    for (final (id, kind) in [('1', 'COPY_MADE'), ('2', 'REFUSED')])
      BackupEvent.fromJson({
        'id': id,
        'kind': kind,
        'at': '2026-12-30T21:41:00Z',
        'by': 'Kandres',
        'code': '0546B2C0',
        'device': id == '1' ? 'PC de la oficina' : null,
        'browser': 'Chrome 143',
        'system': 'Linux',
        'address': '10.0.0.1',
        'copy': id == '1'
            ? {'name': 'copia.p7m', 'digest': 'abc123', 'delivered': true}
            : null,
      }),
  ];
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<void> show(WidgetTester tester, String role) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_Auth(role)),
          phoneLockProvider.overrideWithValue(_Lock()),
          backupsRepositoryProvider.overrideWithValue(_Backups()),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const BackupsPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('el registro se abre después de desbloquear', (tester) async {
    await show(tester, 'SUPER_ADMIN');
    expect(find.textContaining('10.0.0.1'), findsNothing);
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();
    expect(find.text('Copia de los datos'), findsOneWidget);
    expect(find.text('Quién: Kandres (0546B2C0)'), findsNWidgets(2));
    expect(find.textContaining('2026'), findsNWidgets(2));
    expect(find.text('Confirmación que no se pudo comprobar'), findsOneWidget);
    expect(find.text('Confirmó con: PC de la oficina'), findsOneWidget);
    expect(find.text('Huella digital: abc123'), findsOneWidget);
    expect(find.textContaining('4:41'), findsNWidgets(2));
  });

  testWidgets('nadie más lo abre', (tester) async {
    await show(tester, 'PASTOR');
    expect(find.text('Desbloquear'), findsNothing);
  });
}
