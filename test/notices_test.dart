import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/error/app_failure.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/notices/domain/entities/notice.dart';
import 'package:koinonia_mobile/features/notices/domain/entities/notice_choice.dart';
import 'package:koinonia_mobile/features/notices/domain/repositories/notices_repository.dart';
import 'package:koinonia_mobile/features/notices/presentation/pages/notice_choices_page.dart';
import 'package:koinonia_mobile/features/notices/presentation/pages/notices_page.dart';
import 'package:koinonia_mobile/features/notices/presentation/providers/notices_providers.dart';
import 'package:koinonia_mobile/features/notices/domain/repositories/push_repository.dart';
import 'package:koinonia_mobile/features/notices/presentation/providers/push_providers.dart';
import 'package:koinonia_mobile/features/notices/presentation/widgets/notice_bell.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  _Auth({required this.session});

  final bool session;

  @override
  Future<bool> hasSession() async => session;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> expel() async {}
  @override
  Future<String?> email() async => null;
  @override
  Future<Account> fetchAccount() async => const Account(
    displayName: 'Ana',
    code: '4AB37C9D',
    communityAccess: true,
  );
}

class _Notices implements NoticesRepository {
  Object? failure;
  int reads = 0;
  DateTime? readUntil;
  List<Map<String, Object?>> stored = [
    _notice('2', 'URGENT_REPORT', 'Denuncia urgente', '2026-12-26T15:00:00Z'),
    _notice('1', 'SOMETHING_NEW', 'Algo nuevo', '2026-12-25T15:00:00Z'),
  ];

  static Map<String, Object?> _notice(
    String id,
    String kind,
    String title,
    String at,
  ) => {
    'id': id,
    'kind': kind,
    'title': title,
    'text': 'Texto del aviso.',
    'createdAt': at,
    'read': id == '1',
  };

  @override
  Future<Inbox> inbox() async {
    reads++;
    if (failure case final error?) throw error;
    return Inbox.fromJson({
      'unread': stored.where((each) => each['read'] == false).length,
      'notices': stored,
    });
  }

  @override
  Future<void> markRead(DateTime until) async {
    readUntil = until;
    stored = [
      for (final each in stored) {...each, 'read': true},
    ];
  }

  final off = <String>{};

  @override
  Future<List<NoticeChoice>> choices() async => [
    for (final (topic, title) in [('PRAYER', 'Oración'), ('OFFICE', 'Tareas')])
      NoticeChoice(
        topic: topic,
        title: title,
        text: 'Sobre $title.',
        office: topic == 'OFFICE',
        on: !off.contains(topic),
      ),
  ];

  @override
  Future<void> choose(String topic, {required bool on}) async {
    if (failure case final error?) throw error;
    on ? off.remove(topic) : off.add(topic);
  }
}

class _NoPush implements PushRepository {
  @override
  Future<bool> isAvailable() async => false;
  @override
  bool get isOn => false;
  @override
  Future<bool> turnOn() async => false;
  @override
  Future<void> turnOff() async {}
  @override
  Future<void> refresh() async {}
  @override
  Stream<void> get arrivals => const Stream.empty();
  @override
  Stream<void> get openings => const Stream.empty();
}

void main() {
  late _Notices notices;

  setUpAll(() => initializeDateFormatting('es_CO'));
  setUp(() => notices = _Notices());

  Future<void> show(WidgetTester tester, Widget page, {bool session = true}) =>
      tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            authRepositoryProvider.overrideWithValue(_Auth(session: session)),
            noticesRepositoryProvider.overrideWithValue(notices),
            pushRepositoryProvider.overrideWithValue(_NoPush()),
          ],
          child: MaterialApp(home: page),
        ),
      );

  testWidgets('a new notice reaches the bell without leaving the page', (
    tester,
  ) async {
    notices.stored = [];
    await show(tester, const Scaffold(body: NoticeBell()));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Avisos'), findsOneWidget);
    notices.stored = [
      _Notices._notice(
        '3',
        'DATA_CHANGED',
        'Tus datos cambiaron',
        '2026-12-30T15:00:00Z',
      ),
    ];
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Avisos, 1 sin leer'), findsOneWidget);
    final reads = notices.reads;
    // Behind another application it does not ask.
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(minutes: 2));
    expect(notices.reads, reads);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(notices.reads, reads + 1);
  });

  testWidgets('the bell counts what is not read and asks again on return', (
    tester,
  ) async {
    await show(tester, const Scaffold(body: NoticeBell()));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.byTooltip('Avisos, 1 sin leer'), findsOneWidget);

    notices.stored = [];
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.byTooltip('Avisos'), findsOneWidget);
  });

  testWidgets('opening the list reads it, and the new ones stay marked', (
    tester,
  ) async {
    await show(tester, const NoticesPage());
    await tester.pumpAndSettle();
    expect(find.text('Denuncia urgente'), findsOneWidget);
    expect(find.text('Algo nuevo'), findsOneWidget);
    expect(find.textContaining('desde la web'), findsNothing);
    expect(notices.readUntil, DateTime.utc(2026, 12, 26, 15));
    expect(notices.reads, 2);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'Nuevo',
      ),
      findsOneWidget,
    );
  });

  testWidgets('each person keeps a subject off their phone', (tester) async {
    bool isOn() =>
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;
    await show(tester, const NoticeChoicesPage());
    await tester.pumpAndSettle();
    // Those of the office are for who has a role in it.
    expect(find.text('Tareas'), findsNothing);
    expect(isOn(), isTrue);

    notices.failure = const AppFailure.offline();
    await tester.tap(find.text('Oración'));
    await tester.pumpAndSettle();
    expect(isOn(), isTrue);
    expect(
      find.text(AppFailure.messageOf(const AppFailure.offline())),
      findsOneWidget,
    );

    notices.failure = null;
    await tester.tap(find.text('Oración'));
    await tester.pumpAndSettle();
    expect(isOn(), isFalse);
    expect(notices.off, {'PRAYER'});
  });

  testWidgets('without a session nothing is asked, and a failure can heal', (
    tester,
  ) async {
    await show(tester, const NoticesPage(), session: false);
    await tester.pumpAndSettle();
    expect(notices.reads, 0);
    expect(find.textContaining('No tienes avisos'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    notices.failure = const AppFailure.offline();
    await show(tester, const NoticesPage());
    await tester.pumpAndSettle();
    notices.failure = null;
    await tester.tap(find.text('Intentar de nuevo'));
    await tester.pumpAndSettle();
    expect(find.text('Denuncia urgente'), findsOneWidget);
  });
}
