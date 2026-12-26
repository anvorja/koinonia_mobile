import 'package:dio/dio.dart';

import '../error/app_failure.dart';
import 'access_tokens.dart';

class ApiClient {
  ApiClient(this._dio, this._tokens);

  final Dio _dio;
  final AccessTokens _tokens;

  Future<T> get<T>(String path) => _send('GET', path);

  Future<T> post<T>(String path, Object body) =>
      _send('POST', path, body: body);

  Future<T> patch<T>(String path, Object body) =>
      _send('PATCH', path, body: body);

  Future<T> put<T>(String path, Object body) => _send('PUT', path, body: body);

  /// The server answers without content.
  Future<void> delete(String path) => _send<Object?>('DELETE', path);

  Future<T> _send<T>(String method, String path, {Object? body}) async {
    final token = await _tokens.current();
    try {
      return await _call(method, path, token, body);
    } on AppFailure catch (failure) {
      if (failure.status != 401 || token == null) rethrow;
      // The server refused the request before running it: repeating is safe.
      final renewed = await _tokens.renew(token);
      if (renewed == null) rethrow;
      return _call(method, path, renewed, body);
    }
  }

  Future<T> _call<T>(
    String method,
    String path,
    String? token,
    Object? body,
  ) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(
          method: method,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      final data = response.data;
      if (data is T) return data;
      throw const AppFailure.unexpected();
    } on DioException catch (error) {
      throw _failure(error);
    }
  }

  static AppFailure _failure(DioException error) {
    final response = error.response;
    if (response == null) return const AppFailure.offline();
    final status = response.statusCode ?? -1;
    final data = response.data;
    if (data case {
      'code': final String code,
      'message': final String message,
    }) {
      final details = data['details'];
      return AppFailure(
        status: status,
        code: code,
        message: message,
        details: details is Map
            ? {
                for (final entry in details.entries)
                  '${entry.key}': '${entry.value}',
              }
            : const {},
      );
    }
    return AppFailure.unexpected(status);
  }
}
