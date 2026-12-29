import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../agenda/presentation/providers/events_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/datasources/device_phone_lock.dart';
import '../../data/repositories/office_repository_impl.dart';
import '../../domain/entities/office_clearance.dart';
import '../../domain/entities/office_declaration.dart';
import '../../domain/entities/office_event.dart';
import '../../domain/entities/office_group.dart';
import '../../domain/entities/office_person.dart';
import '../../domain/entities/office_prayer.dart';
import '../../domain/entities/office_record.dart';
import '../../domain/entities/office_report.dart';
import '../../domain/entities/office_visit.dart';
import '../../domain/entities/office_work.dart';
import '../../domain/repositories/office_repository.dart';
import '../../domain/repositories/phone_lock.dart';

final officeRepositoryProvider = Provider<OfficeRepository>(
  (ref) => OfficeRepositoryImpl(ref.watch(apiClientProvider)),
);

final phoneLockProvider = Provider<PhoneLock>((ref) => DevicePhoneLock());

/// Whether the owner of the phone proved it is them. It is asked again after
/// some time away and with another session.
final officeOpenProvider = NotifierProvider<OfficeOpen, bool>(OfficeOpen.new);

class OfficeOpen extends Notifier<bool> {
  static const away = Duration(minutes: 1);

  DateTime? _hiddenAt;

  @override
  bool build() {
    ref.watch(sessionChangesProvider);
    final listener = AppLifecycleListener(
      onHide: () => _hiddenAt = DateTime.now(),
      onShow: () {
        final since = _hiddenAt;
        if (since != null && DateTime.now().difference(since) >= away) {
          state = false;
        }
      },
    );
    ref.onDispose(listener.dispose);
    return false;
  }

  Future<Unlock> open() async {
    final answer = await ref.read(phoneLockProvider).ask();
    if (ref.mounted && answer == Unlock.done) state = true;
    return answer;
  }
}

// All of them are forgotten when nobody looks: nothing about other people stays
// in the phone.
final waitingWorkProvider = FutureProvider.autoDispose.family<int, OfficeWork>(
  (ref, work) => ref.watch(officeRepositoryProvider).waiting(work),
);

final officeReportsProvider = FutureProvider.autoDispose
    .family<List<ListedReport>, bool>(
      (ref, closed) =>
          ref.watch(officeRepositoryProvider).reports(closed: closed),
    );

final officeReportProvider = FutureProvider.autoDispose
    .family<OfficeReport, String>(
      (ref, id) => ref.watch(officeRepositoryProvider).report(id),
    );

final officePeopleProvider = FutureProvider.autoDispose
    .family<List<OfficePerson>, String>(
      (ref, text) => ref.watch(officeRepositoryProvider).people(text),
    );

final officeDeclarationsProvider =
    FutureProvider.autoDispose<List<WaitingDeclaration>>(
      (ref) => ref.watch(officeRepositoryProvider).declarations(),
    );

final officeDeclarationProvider = FutureProvider.autoDispose
    .family<DeclarationReview, String>(
      (ref, accountId) =>
          ref.watch(officeRepositoryProvider).declaration(accountId),
    );

final freeRecordsProvider = FutureProvider.autoDispose
    .family<List<FoundRecord>, String>(
      (ref, name) => ref.watch(officeRepositoryProvider).freeRecords(name),
    );

final officePrayersProvider = FutureProvider.autoDispose<List<OfficePrayer>>(
  (ref) => ref.watch(officeRepositoryProvider).prayers(),
);

final publishedPrayersProvider = FutureProvider.autoDispose<List<OfficePrayer>>(
  (ref) => ref.watch(officeRepositoryProvider).publishedPrayers(),
);

final officeVisitsProvider = FutureProvider.autoDispose<List<OfficeVisit>>(
  (ref) => ref.watch(officeRepositoryProvider).visits(),
);

final waitingGroupsProvider = FutureProvider.autoDispose<List<WaitingGroup>>(
  (ref) => ref.watch(officeRepositoryProvider).waitingGroups(),
);

final officialGroupsProvider = FutureProvider.autoDispose<List<OfficialGroup>>(
  (ref) => ref.watch(officeRepositoryProvider).officialGroups(),
);

final clearancesProvider = FutureProvider.autoDispose<ClearanceDesk>(
  (ref) => ref.watch(officeRepositoryProvider).clearances(),
);

final officeEventsProvider = FutureProvider.autoDispose<List<OfficeEvent>>(
  (ref) => ref.watch(officeRepositoryProvider).events(),
);

final scopesProvider = FutureProvider.autoDispose<List<ChurchScope>>(
  (ref) => ref.watch(officeRepositoryProvider).scopes(),
);

final officeRecordsProvider = FutureProvider.autoDispose
    .family<FoundRecords, String>(
      (ref, name) => ref.watch(officeRepositoryProvider).records(name),
    );

final personFileProvider = FutureProvider.autoDispose
    .family<PersonFile, String>(
      (ref, id) => ref.watch(officeRepositoryProvider).personFile(id),
    );

/// Does something and reads again. Any answer, good or bad, may mean that the
/// screen is out of date.
Future<void> changeOffice(
  BuildContext context,
  Future<void> Function(OfficeRepository office) change,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await change(container.read(officeRepositoryProvider));
  } finally {
    container
      ..invalidate(waitingWorkProvider)
      ..invalidate(officeReportsProvider)
      ..invalidate(officeReportProvider)
      ..invalidate(officePeopleProvider)
      ..invalidate(officeDeclarationsProvider)
      ..invalidate(officePrayersProvider)
      ..invalidate(publishedPrayersProvider)
      ..invalidate(officeVisitsProvider)
      ..invalidate(waitingGroupsProvider)
      ..invalidate(officialGroupsProvider)
      ..invalidate(clearancesProvider)
      ..invalidate(officeEventsProvider)
      // The agenda that everyone reads.
      ..invalidate(eventsProvider);
  }
}
