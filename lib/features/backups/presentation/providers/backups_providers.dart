import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/repositories/backups_repository_impl.dart';
import '../../domain/entities/backup_event.dart';
import '../../domain/repositories/backups_repository.dart';

final backupsRepositoryProvider = Provider<BackupsRepository>(
  (ref) => BackupsRepositoryImpl(ref.watch(apiClientProvider)),
);

final backupEventsProvider = FutureProvider.autoDispose<List<BackupEvent>>(
  (ref) => ref.watch(backupsRepositoryProvider).events(),
);
