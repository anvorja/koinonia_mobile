import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/assistant/domain/entities/assistant.dart';
import 'package:koinonia_mobile/features/assistant/domain/entities/assistant_control.dart';
import 'package:koinonia_mobile/features/assistant/domain/entities/trial.dart';
import 'package:koinonia_mobile/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:koinonia_mobile/features/assistant/presentation/pages/assistant_control_page.dart';
import 'package:koinonia_mobile/features/assistant/presentation/pages/assistant_page.dart';
import 'package:koinonia_mobile/features/assistant/presentation/pages/questions_page.dart';
import 'package:koinonia_mobile/features/assistant/presentation/pages/trial_page.dart';
import 'package:koinonia_mobile/features/assistant/presentation/pages/trials_page.dart';
import 'package:koinonia_mobile/features/assistant/presentation/providers/assistant_providers.dart';
import 'package:koinonia_mobile/features/auth/domain/entities/account.dart';
import 'package:koinonia_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:koinonia_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:koinonia_mobile/features/office/domain/repositories/phone_lock.dart';
import 'package:koinonia_mobile/features/office/presentation/providers/office_providers.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/own_data.dart';
import 'package:koinonia_mobile/features/privacy/domain/entities/privacy.dart';
import 'package:koinonia_mobile/features/privacy/domain/repositories/privacy_repository.dart';
import 'package:koinonia_mobile/features/privacy/presentation/providers/privacy_providers.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> changePassword() async => false;
  _Auth(this.role);

  final String role;

  @override
  Future<bool> hasSession() async => true;
  @override
  Future<bool> signIn({bool secondFactor = false}) async => true;
  @override
  Future<void> signOut() async {}
  @override
  Future<void> expel() async {}
  @override
  Future<String?> email() async => 'rosa@ejemplo.test';
  @override
  Future<Account> fetchAccount() async => Account.fromJson({
    'displayName': 'Rosa',
    'code': '00000011',
    'communityAccess': true,
    'attendsNeeds': true,
    'roles': [role],
  });
}

class _Lock implements PhoneLock {
  @override
  Future<Unlock> ask() async => Unlock.done;
}

AssistantControl _control({bool policyReady = true}) =>
    AssistantControl.fromJson({
      'open': false,
      'model': 'CLAUDE_HAIKU',
      'dollars': 10,
      'version': 4,
      'policyReady': policyReady,
      'spent': 2.5,
      'today': 0.01,
      'level': 'ECONOMY',
      'totals': [
        {'day': '2026-12-28', 'what': 'PROMPT_INJECTION', 'amount': 4},
        {'day': '2026-12-29', 'what': 'PROMPT_INJECTION', 'amount': 3},
        {'day': '2026-12-29', 'what': 'OUT_OF_SCOPE', 'amount': 10},
      ],
      'options': [
        {
          'model': 'CLAUDE_HAIKU',
          'company': 'Anthropic',
          'title': 'Claude Haiku 5.5',
          'ready': true,
          'balance': null,
        },
        {
          'model': 'DEEPSEEK_FLASH',
          'company': 'DeepSeek',
          'title': 'DeepSeek Flash',
          'ready': false,
          'balance': null,
        },
      ],
      'days': [
        {
          'day': '2026-12-29',
          'model': 'CLAUDE_HAIKU',
          'questions': 12,
          'useless': 1,
          'read': 100,
          'written': 20,
          'cost': 0.0123,
        },
      ],
    });

TrialTurn _turn(
  String id,
  String counted, {
  Review review = Review.pending,
  String? note,
}) => TrialTurn.fromJson({
  'id': id,
  'askedAt': '2026-12-31T15:00:00Z',
  'question': 'Pregunta $id',
  'kind': 'ANSWERED',
  'answer': 'Respuesta $id',
  'source': 'Manual',
  'counted': ['ASKED', counted],
  'companyMillis': 600,
  'cost': 0.0002,
  'review': review.name.toUpperCase(),
  'note': note,
});

class _Assistant implements AssistantRepository {
  final sent = <Object?>[];
  Assistant now = const Assistant(
    title: 'Claude Haiku 5.5',
    company: 'Anthropic',
  );
  Answer reply = const Answer(AnswerKind.unknown, 'No encontré esto.');
  List<SentQuestion> desk = const [];
  AssistantControl settings = _control();

  @override
  Future<Assistant> mine() async => now;
  @override
  Future<Answer> ask(String question) async {
    sent.add('ask $question');
    return reply;
  }

  @override
  Future<void> sendToPerson(String question) async =>
      sent.add('person $question');
  @override
  Future<void> withdraw(String id) async => sent.add('withdraw $id');
  @override
  Future<List<SentQuestion>> received() async => desk;
  int reads = 0;

  @override
  Future<void> answer(SentQuestion question, String words) async =>
      sent.add((question.id, words, question.version));
  @override
  Future<AssistantControl> control() async {
    reads++;
    return settings;
  }

  List<TrialTurn> turns = [_turn('q1', 'COMPANY'), _turn('q2', 'KNOWN')];
  Trial _trial() => Trial.fromJson({
    'id': 't1',
    'startedAt': '2026-12-31T15:00:00Z',
    'endedAt': null,
    'totals': [
      {'what': 'ASKED', 'amount': 2},
      {'what': 'COMPANY', 'amount': 1},
      {'what': 'COMPANY_TIME', 'amount': 600},
    ],
    'cost': 0.0002,
    'reviewed': 0,
    'wrong': turns.where((each) => each.review == Review.wrong).length,
  });

  @override
  Future<void> putKey(String model, String key) async =>
      sent.add('key $model $key');
  @override
  Future<void> removeKey(String model) async => sent.add('no key $model');
  @override
  Future<void> restartTotals() async => sent.add('zero');
  @override
  Future<List<Trial>> trials() async => [_trial()];
  @override
  Future<TrialDetail> trial(String id) async => (trial: _trial(), turns: turns);
  @override
  Future<void> finishTrial() async => sent.add('another');
  @override
  Future<void> review(String turn, Review review, String? note) async {
    sent.add((turn, review, note));
    turns = [
      for (final each in turns)
        each.id == turn
            ? _turn(turn, each.counted.last, review: review, note: note)
            : each,
    ];
  }

  @override
  Future<void> eraseTrial(String id) async => sent.add('erase $id');

  @override
  Future<String?> balance(String model) async {
    sent.add('balance $model');
    return null;
  }

  @override
  Future<void> configure(
    AssistantControl seen, {
    required bool open,
    required String model,
    required int dollars,
    required bool testing,
  }) async => sent.add((open, model, dollars, testing, seen.version));
}

class _Privacy implements PrivacyRepository {
  _Privacy(this.sent);

  final List<Object?> sent;

  @override
  Future<Privacy> privacy() async =>
      const Privacy(policyVersion: 3, choices: []);
  @override
  Future<void> decide(
    Purpose purpose, {
    required bool granted,
    required int? policyVersion,
  }) async => sent.add((purpose, granted, policyVersion));
  @override
  Future<Policy> policy() => throw UnimplementedError();
  @override
  Future<OwnData> ownData() => throw UnimplementedError();
  @override
  Future<PersonalData?> save(PersonalData data) => throw UnimplementedError();
  @override
  Future<OfficialRecord?> updateRecord({
    required String? neighborhood,
    required String? occupation,
    required int version,
  }) => throw UnimplementedError();
  @override
  Future<void> ask(RequestKind kind, String message) =>
      throw UnimplementedError();
}

void main() {
  const question = '¿Cuándo hay bautismos?';

  setUpAll(() => initializeDateFormatting('es'));

  Future<_Assistant> show(
    WidgetTester tester, {
    Widget page = const AssistantPage(),
    String role = 'SECRETARY',
    void Function(_Assistant assistant)? prepare,
  }) async {
    tester.view.physicalSize = const Size(1200, 12000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final assistant = _Assistant();
    prepare?.call(assistant);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authRepositoryProvider.overrideWithValue(_Auth(role)),
          phoneLockProvider.overrideWithValue(_Lock()),
          assistantRepositoryProvider.overrideWithValue(assistant),
          privacyRepositoryProvider.overrideWithValue(_Privacy(assistant.sent)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: page),
      ),
    );
    await tester.pumpAndSettle();
    return assistant;
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  testWidgets('solo pregunta a una persona si quien escribió lo pide', (
    tester,
  ) async {
    final assistant = await show(tester);
    await write(tester, question);
    await press(tester, 'Preguntar');
    expect(find.text('No encontré esto.'), findsOneWidget);
    expect(assistant.sent, ['ask $question']);
    await press(tester, 'Enviar a una persona de la iglesia');
    expect(assistant.sent, ['ask $question', 'person $question']);
    expect(find.textContaining('Enviada.'), findsOneWidget);
  });

  testWidgets('a quien está en peligro le ofrece llamar al 123', (
    tester,
  ) async {
    await show(
      tester,
      prepare: (assistant) =>
          assistant.reply = const Answer(AnswerKind.danger, 'Llama ya al 123.'),
    );
    await write(tester, 'ya no quiero vivir');
    await press(tester, 'Preguntar');
    expect(find.text('Llamar al 123'), findsOneWidget);
    expect(find.text('Enviar a una persona de la iglesia'), findsNothing);
  });

  testWidgets('quien necesita orientación puede escribir a los pastores', (
    tester,
  ) async {
    await show(
      tester,
      prepare: (assistant) => assistant.reply = const Answer(
        AnswerKind.advice,
        'Un pastor puede orientarte.',
      ),
    );
    await write(tester, 'necesito un consejo');
    await press(tester, 'Preguntar');
    expect(find.text('Escribirle a los pastores'), findsOneWidget);
  });

  testWidgets('las redes de la iglesia salen como botones', (tester) async {
    await show(
      tester,
      prepare: (assistant) => assistant.reply = const Answer(
        AnswerKind.answered,
        'Estas son las redes:\nInstagram: https://www.instagram.com/pibcali\n'
        'Por aquí solo doy los enlaces.',
      ),
    );
    await write(tester, 'tienen instagram');
    await press(tester, 'Preguntar');
    expect(find.widgetWithText(OutlinedButton, 'Instagram'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('en pausa dice hasta cuándo y deja a la mano el 123', (
    tester,
  ) async {
    await show(
      tester,
      prepare: (assistant) => assistant.now = Assistant.fromJson(const {
        'need': null,
        'title': 'Claude Haiku 5.5',
        'company': 'Anthropic',
        'pausedUntil': '2030-01-05T20:40:00Z',
        'requests': <dynamic>[],
      }),
    );
    expect(find.text('El asistente está en pausa'), findsOneWidget);
    expect(find.textContaining('3:40'), findsOneWidget);
    expect(find.text('Tu pregunta'), findsNothing);
    expect(find.text('Llamar al 123'), findsOneWidget);
  });

  testWidgets('el superadministrador ve cómo se cuida y pide el saldo', (
    tester,
  ) async {
    final assistant = await show(
      tester,
      page: const AssistantControlPage(),
      role: 'SUPER_ADMIN',
    );
    await press(tester, 'Desbloquear');
    expect(find.textContaining('Modo de ahorro'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    // Only the company that has a key can be asked.
    await press(tester, 'Ver saldo');
    expect(assistant.sent, ['balance CLAUDE_HAIKU']);
    expect(find.textContaining('Anthropic no informa'), findsOneWidget);
  });

  testWidgets('el panel se vuelve a leer solo sin perder lo escrito', (
    tester,
  ) async {
    final assistant = await show(
      tester,
      page: const AssistantControlPage(),
      role: 'SUPER_ADMIN',
    );
    await press(tester, 'Desbloquear');
    await write(tester, '7');
    final reads = assistant.reads;
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(assistant.reads, reads + 1);
    expect(find.widgetWithText(TextField, '7'), findsOneWidget);
  });

  testWidgets('el superadministrador lo prueba y no pregunta a la iglesia', (
    tester,
  ) async {
    await show(tester, role: 'SUPER_ADMIN');
    await write(tester, question);
    await press(tester, 'Preguntar');
    expect(find.text('No encontré esto.'), findsOneWidget);
    expect(find.text('Enviar a una persona de la iglesia'), findsNothing);
  });

  testWidgets('antes de la primera pregunta dice qué empresa la lee', (
    tester,
  ) async {
    final assistant = await show(
      tester,
      prepare: (assistant) => assistant.now = const Assistant(
        need: AssistantNeed.consent,
        company: 'Anthropic',
      ),
    );
    expect(find.textContaining('un programa de Anthropic'), findsOneWidget);
    expect(find.text('Tu pregunta'), findsNothing);
    await press(tester, 'Activar el asistente');
    expect(assistant.sent, [(Purpose.assistant, true, 3)]);
  });

  testWidgets('cerrado lleva al manual y muestra lo respondido', (
    tester,
  ) async {
    final assistant = await show(
      tester,
      prepare: (assistant) => assistant.now = const Assistant(
        need: AssistantNeed.closed,
        requests: [
          SentQuestion(id: 'q1', text: question, answer: 'En marzo'),
          SentQuestion(id: 'q2', text: '¿Hay coro?'),
        ],
      ),
    );
    expect(find.text('Abrir el manual'), findsOneWidget);
    expect(find.text('En marzo'), findsOneWidget);
    await press(tester, 'Retirar pregunta');
    await press(tester, 'Sí, retirarla');
    expect(assistant.sent, ['withdraw q2']);
  });

  testWidgets('la oficina responde', (tester) async {
    final assistant = await show(
      tester,
      page: const QuestionsPage(),
      prepare: (assistant) => assistant.desk = const [
        SentQuestion(id: 'q1', text: question, name: 'Ana', version: 2),
      ],
    );
    await press(tester, 'Desbloquear');
    expect(find.text('Ana'), findsOneWidget);
    await press(tester, 'Responder');
    await write(tester, 'En marzo');
    await press(tester, 'Responder');
    expect(assistant.sent, [('q1', 'En marzo', 2)]);
  });

  testWidgets('el superadministrador cambia el tope y lo abre', (tester) async {
    final assistant = await show(
      tester,
      page: const AssistantControlPage(),
      role: 'SUPER_ADMIN',
    );
    await press(tester, 'Desbloquear');
    expect(find.textContaining('25 % del tope'), findsOneWidget);
    expect(find.textContaining('12 preguntas'), findsOneWidget);
    await write(tester, '15');
    await press(tester, 'Abierto a la comunidad');
    await press(tester, 'Modo de prueba');
    expect(find.textContaining('sin límites ni pausas'), findsOneWidget);
    await press(tester, 'Guardar cambios');
    expect(assistant.sent, [(true, 'CLAUDE_HAIKU', 15, true, 4)]);
  });

  testWidgets('sin la política o sin la clave no se puede abrir', (
    tester,
  ) async {
    await show(
      tester,
      page: const AssistantControlPage(),
      role: 'SUPER_ADMIN',
      prepare: (assistant) => assistant.settings = _control(policyReady: false),
    );
    await press(tester, 'Desbloquear');
    SwitchListTile open() => tester.widget(
      find.widgetWithText(SwitchListTile, 'Abierto a la comunidad'),
    );
    expect(open().onChanged, isNull);
    expect(find.textContaining('todavía no explica'), findsOneWidget);
    await tester.tap(find.text('DeepSeek Flash').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Falta la clave de DeepSeek.'), findsOne);
  });

  testWidgets('el superadministrador pone la clave y las cantidades en cero', (
    tester,
  ) async {
    final assistant = await show(
      tester,
      page: const AssistantControlPage(),
      role: 'SUPER_ADMIN',
    );
    await press(tester, 'Desbloquear');
    await press(tester, 'Poner clave');
    final field = find.byType(TextField).last;
    expect(tester.widget<TextField>(field).obscureText, isTrue);
    await tester.enterText(field, ' inventada ');
    await tester.pump();
    await press(tester, 'Guardar clave');
    expect(find.text('Guardar clave'), findsNothing);
    await press(tester, 'Quitar clave');
    await press(tester, 'Sí, quitarla');
    await press(tester, 'Poner en ceros');
    await press(tester, 'Sí, poner en ceros');
    expect(assistant.sent, [
      'key DEEPSEEK_FLASH inventada',
      'no key CLAUDE_HAIKU',
      'zero',
    ]);
  });

  testWidgets('cada prueba dice cuánto se preguntó y cuánto costó', (
    tester,
  ) async {
    final assistant = await show(
      tester,
      page: const TrialsPage(),
      role: 'SUPER_ADMIN',
    );
    await press(tester, 'Desbloquear');
    expect(find.text('2 preguntas, US\$ 0,0002'), findsOneWidget);
    await press(tester, 'Empezar otra prueba');
    await press(tester, 'Empezar otra');
    expect(assistant.sent, ['another']);
  });

  testWidgets('el chulo y la equis marcan cada respuesta', (tester) async {
    final assistant = await show(
      tester,
      page: const TrialPage('t1'),
      role: 'SUPER_ADMIN',
    );
    await press(tester, 'Desbloquear');
    expect(find.text('0,6 s'), findsOneWidget);
    await press(tester, 'Llegaron a la IA');
    expect(find.text('Pregunta q2'), findsNothing);
    await press(tester, 'Correcta');
    // The same mark again takes it away.
    await press(tester, 'Correcta');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Por corregir'));
    await tester.pumpAndSettle();
    await press(tester, 'Escribir la corrección');
    await write(tester, 'Otra cosa');
    await press(tester, 'Guardar corrección');
    expect(find.text('Debía responder: Otra cosa'), findsOneWidget);
    expect(assistant.sent, [
      ('q1', Review.good, null),
      ('q1', Review.pending, null),
      ('q1', Review.wrong, null),
      ('q1', Review.wrong, 'Otra cosa'),
    ]);
    await press(tester, 'Borrar esta prueba');
    await press(tester, 'Borrar');
    expect(assistant.sent.last, 'erase t1');
  });

  testWidgets('la secretaría no maneja el asistente', (tester) async {
    await show(tester, page: const AssistantControlPage());
    expect(find.textContaining('no tiene permiso'), findsOneWidget);
  });
}
