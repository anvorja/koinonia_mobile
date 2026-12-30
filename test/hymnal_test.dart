import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:koinonia_mobile/core/error/app_failure.dart';
import 'package:koinonia_mobile/core/network/access_tokens.dart';
import 'package:koinonia_mobile/core/network/api_client.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';
import 'package:koinonia_mobile/features/hymnal/data/repositories/hymnal_repository_impl.dart';
import 'package:koinonia_mobile/features/hymnal/domain/entities/hymnal.dart';
import 'package:koinonia_mobile/features/hymnal/domain/repositories/hymnal_repository.dart';
import 'package:koinonia_mobile/features/hymnal/presentation/pages/hymn_page.dart';
import 'package:koinonia_mobile/features/hymnal/presentation/pages/hymnal_page.dart';
import 'package:koinonia_mobile/features/hymnal/presentation/providers/hymnal_providers.dart';

const _folder = '/himnario/secreta';
const _index = {
  'pages': 4,
  'hymns': [
    {'number': 1, 'title': 'Primero', 'page': 1},
    {'number': 2, 'title': '¡Oh, Canción!', 'page': 2},
    {'number': 12, 'title': 'Doce', 'page': 4},
    {'number': 13, 'title': 'Trece', 'page': 4},
  ],
};
final _hymnal = Hymnal.fromJson(_folder, _index);
final _image = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=',
);

class _Hymnals implements HymnalRepository {
  _Hymnals({this.hymnal, this.failure});

  final Hymnal? hymnal;
  AppFailure? failure;
  final kept = <int>{};

  @override
  Future<Hymnal?> open() async => hymnal;
  @override
  Future<Uint8List> page(Hymnal hymnal, int page) async {
    if (failure case final failure?) throw failure;
    kept.add(page);
    return _image;
  }

  @override
  Future<int> saved(Hymnal hymnal) async => kept.length;
}

class _Site implements HttpClientAdapter {
  bool offline = false;
  final asked = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, _, _) async {
    asked.add(options);
    if (offline) {
      throw DioException.connectionError(requestOptions: options, reason: '');
    }
    final json = {
      '/api/v1/me/hymnal': {'folder': _folder},
      '$_folder/indice.json': _index,
    }[options.path];
    return json == null
        ? ResponseBody.fromBytes(_image, 200)
        : ResponseBody.fromString(
            jsonEncode(json),
            200,
            headers: {
              'content-type': ['application/json'],
            },
          );
  }

  @override
  void close({bool force = false}) {}
}

class _Tokens implements AccessTokens {
  @override
  Future<String?> current() async => 'llave';
  @override
  Future<String?> renew(String rejected) async => null;
}

Future<void> _open(WidgetTester tester, _Hymnals hymnals, String at) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [hymnalRepositoryProvider.overrideWithValue(hymnals)],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: GoRouter(
          initialLocation: at,
          routes: [
            GoRoute(
              path: '/inicio/himnario',
              builder: (_, _) => const Scaffold(body: HymnalPage()),
              routes: [
                GoRoute(
                  path: ':page',
                  builder: (_, state) => Scaffold(
                    body: HymnPage(
                      page: int.parse(state.pathParameters['page']!),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('busca por número y por título sin importar las tildes', () {
    List<int> numbers(String text) => [
      for (final each in _hymnal.search(text)) each.number,
    ];
    expect(numbers(''), [1, 2, 12, 13]);
    expect(numbers('1'), [1, 12, 13]);
    expect(numbers('OH cancion'), [2]);
    expect(numbers('nada'), isEmpty);
    expect(_hymnal.titleOf(3), '2. ¡Oh, Canción!');
    expect(_hymnal.titleOf(4), '12. Doce / 13. Trece');
  });

  test('lo guardado se lee sin internet y sin mandar la llave', () async {
    final home = await Directory.systemTemp.createTemp('himnario');
    addTearDown(() => home.delete(recursive: true));
    final site = _Site();
    Dio dio() => Dio()..httpClientAdapter = site;
    final hymnals = HymnalRepositoryImpl(
      ApiClient(dio(), _Tokens()),
      dio(),
      () async => home,
    );
    final hymnal = (await hymnals.open())!;
    expect(await hymnals.saved(hymnal), 0);
    expect(await hymnals.page(hymnal, 2), _image);
    expect(site.asked.last.path, '$_folder/002.png');
    expect(site.asked.last.headers.containsKey('Authorization'), isFalse);
    site.offline = true;
    final again = (await hymnals.open())!;
    expect(again.hymns, hasLength(4));
    expect(await hymnals.page(again, 2), _image);
    expect(await hymnals.saved(again), 1);
    await expectLater(hymnals.page(again, 3), throwsA(isA<AppFailure>()));
  });

  testWidgets('encuentra un himno, lo abre y pasa la página', (tester) async {
    await _open(tester, _Hymnals(hymnal: _hymnal), '/inicio/himnario');
    expect(find.text('4 himnos'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cancion');
    await tester.pumpAndSettle();
    expect(find.text('1 himno'), findsOneWidget);
    await tester.tap(find.text('¡Oh, Canción!'));
    await tester.pumpAndSettle();
    expect(find.text('2. ¡Oh, Canción!'), findsOneWidget);
    await tester.tap(find.byTooltip('Página siguiente'));
    await tester.pumpAndSettle();
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.text('12. Doce / 13. Trece'), findsOneWidget);
  });

  testWidgets('ampliada no pasa la página al moverla', (tester) async {
    await _open(tester, _Hymnals(hymnal: _hymnal), '/inicio/himnario/1');
    final sheet = tester.getCenter(find.byType(PageView));
    await tester.tapAt(sheet);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(sheet);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('1. Primero'), findsOneWidget);
  });

  testWidgets('guarda todo, y si falla lo dice y se puede repetir', (
    tester,
  ) async {
    final hymnals = _Hymnals(
      hymnal: _hymnal,
      failure: const AppFailure.offline(),
    );
    await _open(tester, hymnals, '/inicio/himnario');
    final keep = find.text('Guardar en este celular');
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pumpAndSettle();
    expect(find.textContaining('No pudimos conectarnos'), findsOneWidget);
    hymnals.failure = null;
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pumpAndSettle();
    expect(hymnals.kept, {1, 2, 3, 4});
    expect(
      find.textContaining('está guardado en este celular'),
      findsOneWidget,
    );
  });

  testWidgets('sin publicar lo dice', (tester) async {
    await _open(tester, _Hymnals(), '/inicio/himnario');
    expect(find.text('El himnario todavía no está publicado.'), findsOneWidget);
  });
}
