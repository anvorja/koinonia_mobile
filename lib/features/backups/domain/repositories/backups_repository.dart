import '../entities/backup_event.dart';

abstract interface class BackupsRepository {
  Future<List<BackupEvent>> events();
}
