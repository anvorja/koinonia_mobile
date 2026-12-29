import 'package:dio/dio.dart';

import '../../../../core/error/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/nearby.dart';
import '../../domain/repositories/nearby_repository.dart';

class NearbyRepositoryImpl implements NearbyRepository {
  const NearbyRepositoryImpl(this._api, this._files, this._mapUrl);

  static const _own = '/api/v1/me/nearby';

  final ApiClient _api;

  /// Apart from [_api]: the map is public, so the session does not go with it.
  final Dio _files;

  /// Our own site. No other company learns what someone looks at.
  final String _mapUrl;

  @override
  Future<OwnNearby> own() async => OwnNearby.fromJson(await _api.get(_own));

  @override
  Future<void> markHome(Place home) =>
      _api.put<Object?>('$_own/home', home.toJson());

  @override
  Future<void> forgetHome() => _api.delete('$_own/home');

  @override
  Future<Neighbours> search(Closeness within) async => Neighbours.fromJson(
    await _api.get('/api/v1/community/nearby?within=${within.code}'),
  );

  @override
  Future<Neighbours> everyone() async =>
      Neighbours.fromJson(await _api.get('/api/v1/admin/nearby'));

  @override
  Future<String> mapStyle({required bool dark}) async {
    try {
      final style = await _files.get<String>(
        '$_mapUrl/mapas/${dark ? 'oscuro' : 'claro'}.json',
        options: Options(responseType: ResponseType.plain),
      );
      return style.data!.replaceAll('{base}', _mapUrl);
    } on DioException catch (error) {
      throw error.response == null
          ? const AppFailure.offline()
          : const AppFailure.unexpected();
    }
  }
}
