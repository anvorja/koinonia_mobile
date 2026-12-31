import '../../../../core/network/api_client.dart';
import '../../domain/entities/backup_event.dart';
import '../../domain/repositories/backups_repository.dart';

class BackupsRepositoryImpl implements BackupsRepository {
  const BackupsRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<BackupEvent>> events() async {
    final found = await _api.get<List<dynamic>>(
      '/api/v1/admin/backups/history',
    );
    return [
      for (final each in found)
        BackupEvent.fromJson(each as Map<String, dynamic>),
    ];
  }
}
