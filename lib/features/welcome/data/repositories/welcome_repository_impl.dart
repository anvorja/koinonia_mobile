import '../../../../core/network/api_client.dart';
import '../../domain/entities/welcome_content.dart';
import '../../domain/repositories/welcome_repository.dart';

class WelcomeRepositoryImpl implements WelcomeRepository {
  const WelcomeRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<WelcomeContent>> contents() async {
    final items = await _api.get<List<dynamic>>('/api/v1/welcome/contents');
    return [
      for (final item in items)
        WelcomeContent.fromJson(item as Map<String, dynamic>),
    ];
  }
}
