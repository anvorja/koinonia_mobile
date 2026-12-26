import '../../../../core/network/api_client.dart';
import '../../domain/entities/chapter.dart';
import '../../domain/repositories/manual_repository.dart';

class ManualRepositoryImpl implements ManualRepository {
  const ManualRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Chapter>> chapters() async => [
    for (final chapter in (await _api.get<List<dynamic>>(
      '/api/v1/me/manual',
    )).cast<Map<String, dynamic>>())
      Chapter.fromJson(chapter),
  ];
}
