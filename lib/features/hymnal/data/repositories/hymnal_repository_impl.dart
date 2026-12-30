import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/hymnal.dart';
import '../../domain/repositories/hymnal_repository.dart';

/// The pages are files of the web, not of the server: [_site] never gets the
/// token of anyone.
class HymnalRepositoryImpl implements HymnalRepository {
  const HymnalRepositoryImpl(this._api, this._site, this._home);

  final ApiClient _api;
  final Dio _site;

  /// The private folder of the application.
  final Future<Directory> Function() _home;

  @override
  Future<Hymnal?> open() async {
    final copy = File('${(await _home()).path}/himnario/indice.json');
    try {
      final answer = await _api.get<Map<String, dynamic>>('/api/v1/me/hymnal');
      final folder = answer['folder'] as String?;
      if (folder == null) return null;
      final index = await _index('$folder/indice.json');
      final hymnal = Hymnal.fromJson(folder, index);
      await _write(copy, utf8.encode(jsonEncode({...index, 'folder': folder})));
      return hymnal;
    } on AppFailure catch (failure) {
      if (!failure.canRetry || !await copy.exists()) rethrow;
      final index =
          jsonDecode(await copy.readAsString()) as Map<String, dynamic>;
      return Hymnal.fromJson(index['folder'] as String, index);
    }
  }

  @override
  Future<Uint8List> page(Hymnal hymnal, int page) async {
    final name = '${'$page'.padLeft(3, '0')}.png';
    final copy = File('${(await _folder(hymnal)).path}/$name');
    if (await copy.exists()) return copy.readAsBytes();
    final bytes = await _download('${hymnal.folder}/$name');
    await _write(copy, bytes);
    return bytes;
  }

  @override
  Future<int> saved(Hymnal hymnal) async {
    final folder = await _folder(hymnal);
    if (!await folder.exists()) return 0;
    return folder.list().where((each) => each.path.endsWith('.png')).length;
  }

  /// Another edition of the hymnal has another folder.
  Future<Directory> _folder(Hymnal hymnal) async => Directory(
    '${(await _home()).path}/himnario/${hymnal.folder.split('/').last}',
  );

  Future<Map<String, dynamic>> _index(String path) async =>
      jsonDecode(utf8.decode(await _download(path))) as Map<String, dynamic>;

  Future<Uint8List> _download(String path) async {
    try {
      final response = await _site.get<List<int>>(
        path,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data!);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      throw status == null
          ? const AppFailure.offline()
          : AppFailure.unexpected(status);
    }
  }

  /// Whole or not at all: a page cut in half would stay broken.
  static Future<void> _write(File file, List<int> bytes) async {
    await file.parent.create(recursive: true);
    final draft = File('${file.path}.parte');
    await draft.writeAsBytes(bytes, flush: true);
    await draft.rename(file.path);
  }
}
