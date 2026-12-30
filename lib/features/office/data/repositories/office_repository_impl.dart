import '../../../../core/dates/church_dates.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/domain/entities/church_role.dart';
import '../../../visits/domain/entities/visit.dart';
import '../../../volunteers/domain/entities/volunteering.dart';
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

class OfficeRepositoryImpl implements OfficeRepository {
  const OfficeRepositoryImpl(this._api);

  static const _admin = '/api/v1/admin';
  static const _reports = '$_admin/reports';
  static const _accounts = '$_admin/accounts';
  static const _declarations = '$_admin/declarations';
  static const _prayers = '$_admin/prayers';
  static const _visits = '$_admin/visits';
  static const _groups = '$_admin/groups';
  static const _events = '$_admin/events';
  static const _records = '$_admin/records';
  static const _clearances = '$_admin/clearances';

  final ApiClient _api;

  Future<List<Map<String, dynamic>>> _list(String path) async => [
    for (final item in await _api.get<List<dynamic>>(path))
      item as Map<String, dynamic>,
  ];

  @override
  Future<int> waiting(OfficeWork work) async {
    // Reading the list would open what each person needs.
    if (work == OfficeWork.sharing) {
      final json = await _api.get<Map<String, dynamic>>(
        '$_admin/${work.path}/waiting',
      );
      return json['count'] as int;
    }
    if (work == OfficeWork.store) {
      final json = await _api.get<Map<String, dynamic>>('/api/v1/me/store');
      return json['waiting'] as int;
    }
    if (work == OfficeWork.learning) {
      final json = await _api.get<Map<String, dynamic>>('$_admin/${work.path}');
      return [
        for (final part in ['workshops', 'mentors'])
          ...(json[part] as List<dynamic>).cast<Map<String, dynamic>>(),
      ].where(work.waits).length;
    }
    if (work == OfficeWork.homes) {
      final json = await _api.get<Map<String, dynamic>>('$_admin/${work.path}');
      // Whoever only reads them has nothing to answer.
      return json['decides'] != true
          ? 0
          : (json['offers'] as List<dynamic>)
                .cast<Map<String, dynamic>>()
                .where(work.waits)
                .length;
    }
    // These come with something else around them.
    final inside = switch (work) {
      OfficeWork.clearances => 'waiting',
      OfficeWork.newcomers || OfficeWork.care => 'cases',
      _ => null,
    };
    final path = '$_admin/${work.path}';
    final items = inside == null
        ? await _list(path)
        : ((await _api.get<Map<String, dynamic>>(path))[inside]
                  as List<dynamic>)
              .cast<Map<String, dynamic>>();
    final incidents = work == OfficeWork.care
        ? (await _list(
            '$_admin/care-incidents',
          )).where((each) => each['reviewedAt'] == null).length
        : 0;
    return items.where(work.waits).length + incidents;
  }

  @override
  Future<List<ListedReport>> reports({required bool closed}) async => [
    for (final item in await _list('$_reports?closed=$closed'))
      ListedReport.fromJson(item),
  ];

  @override
  Future<OfficeReport> report(String id) async =>
      OfficeReport.fromJson(await _api.get('$_reports/$id'));

  @override
  Future<void> take(OfficeReport report) => _api.post<Object?>(
    '$_reports/${report.listed.id}/assignment',
    {'version': report.version},
  );

  @override
  Future<void> linkAccount(OfficeReport report, String code) =>
      _api.put<Object?>('$_reports/${report.listed.id}/account', {
        'code': code.trim(),
        'version': report.version,
      });

  @override
  Future<void> addNote(String reportId, String text) =>
      _api.post<Object?>('$_reports/$reportId/notes', {'text': text});

  @override
  Future<void> hideProfile(String reportId, String reason) =>
      _api.put<Object?>('$_reports/$reportId/hidden-profile', {'text': reason});

  @override
  Future<void> showProfile(String reportId) =>
      _api.delete('$_reports/$reportId/hidden-profile');

  @override
  Future<void> close(
    OfficeReport report,
    ReportOutcome outcome,
    String answer,
  ) => _api.post<Object?>('$_reports/${report.listed.id}/closure', {
    'outcome': outcome.code,
    'answer': answer,
    'version': report.version,
  });

  @override
  Future<void> reopen(OfficeReport report, String reason) => _api.post<Object?>(
    '$_reports/${report.listed.id}/reopening',
    {'reason': reason, 'version': report.version},
  );

  @override
  Future<List<OfficePerson>> people(String text) async => [
    for (final item in await _list(
      '$_accounts?query=${Uri.encodeQueryComponent(text)}',
    ))
      OfficePerson.fromJson(item),
  ];

  @override
  Future<void> suspend(String personId, String reason, {DateTime? lastDay}) =>
      _api.put<Object?>('$_accounts/$personId/suspension', {
        'reason': reason,
        'lastDay': lastDay == null ? null : toIsoDay(lastDay),
      });

  @override
  Future<void> closeAccount(String personId, String reason, String code) =>
      _api.put<Object?>('$_accounts/$personId/closure', {
        'reason': reason,
        'code': code,
      });

  @override
  Future<void> reopenAccount(String personId) =>
      _api.delete('$_accounts/$personId/closure');

  @override
  Future<void> reactivate(String personId) =>
      _api.delete('$_accounts/$personId/suspension');

  @override
  Future<List<WaitingDeclaration>> declarations() async => [
    for (final item in await _list(_declarations))
      WaitingDeclaration.fromJson(item),
  ];

  @override
  Future<DeclarationReview> declaration(String accountId) async =>
      DeclarationReview.fromJson(
        accountId,
        await _api.get('$_declarations/$accountId'),
      );

  @override
  Future<List<FoundRecord>> freeRecords(String name) async {
    final found = await _api.get<Map<String, dynamic>>(
      '$_records?name=${Uri.encodeQueryComponent(name)}&page=0',
    );
    return [
      for (final item in found['items'] as List<dynamic>)
        if (item case {
          'hasAccount': false,
          'id': final String id,
          'legalName': final String legalName,
        })
          FoundRecord(id: id, legalName: legalName),
    ];
  }

  @override
  Future<void> joinRecord(
    DeclarationReview review,
    String recordId,
    String note,
  ) => _api.post<Object?>('$_declarations/${review.accountId}/join', {
    'recordId': recordId,
    'note': note,
    'version': review.version,
  });

  @override
  Future<void> registerPerson(
    DeclarationReview review,
    NewRecord record, {
    required bool anyway,
  }) => _api.post<Object?>('$_declarations/${review.accountId}/record', {
    'legalName': record.legalName,
    'membership': record.membership.code,
    'birthDate': _day(record.birthDate),
    'attendingSince': _day(record.attendingSince),
    'baptism': record.baptism.code,
    'baptizedOn': _day(record.baptizedOn),
    'note': record.note,
    'confirmed': [for (final fact in record.checked) fact.code],
    'version': review.version,
    'anyway': anyway,
  });

  static String? _day(DateTime? day) => day == null ? null : toIsoDay(day);

  @override
  Future<void> rejectDeclaration(DeclarationReview review, String reason) =>
      _api.post<Object?>('$_declarations/${review.accountId}/rejection', {
        'reason': reason,
        'version': review.version,
      });

  @override
  Future<List<OfficePrayer>> prayers() async => [
    for (final item in await _list(_prayers)) OfficePrayer.fromJson(item),
  ];

  @override
  Future<List<OfficePrayer>> publishedPrayers() async => [
    for (final item in await _list('$_prayers/published'))
      OfficePrayer.fromJson(item),
  ];

  @override
  Future<void> publishPrayer(OfficePrayer prayer) => _api.post<Object?>(
    '$_prayers/${prayer.id}/publication',
    {'version': prayer.version},
  );

  @override
  Future<void> returnPrayer(OfficePrayer prayer, String reason) =>
      _api.post<Object?>('$_prayers/${prayer.id}/return', {
        'reason': reason,
        'version': prayer.version,
      });

  @override
  Future<void> receivePrayer(OfficePrayer prayer) => _api.post<Object?>(
    '$_prayers/${prayer.id}/reception',
    {'version': prayer.version},
  );

  @override
  Future<List<OfficeVisit>> visits() async => [
    for (final item in await _list(_visits)) OfficeVisit.fromJson(item),
  ];

  @override
  Future<HomeAddress> visitAddress(String visitId) async =>
      HomeAddress.fromJson(await _api.get('$_visits/$visitId/address'));

  @override
  Future<void> chooseVisitor(OfficeVisit visit, String code) =>
      _api.put<Object?>('$_visits/${visit.id}/visitor', {
        'code': code,
        'version': visit.version,
      });

  @override
  Future<void> closeVisit(OfficeVisit visit, {required bool done}) =>
      _api.post<Object?>('$_visits/${visit.id}/end', {
        'done': done,
        'version': visit.version,
      });

  @override
  Future<List<WaitingGroup>> waitingGroups() async => [
    for (final item in await _list(_groups)) WaitingGroup.fromJson(item),
  ];

  @override
  Future<void> approveGroup(WaitingGroup group) => _api.post<Object?>(
    '$_groups/${group.id}/approval',
    {'version': group.version},
  );

  @override
  Future<void> refuseGroup(
    WaitingGroup group,
    GroupRefusal refusal,
    String reason,
  ) => _api.post<Object?>('$_groups/${group.id}/${refusal.path}', {
    'reason': reason,
    'version': group.version,
  });

  @override
  Future<List<OfficialGroup>> officialGroups() async => [
    for (final item in await _list('$_groups/official'))
      OfficialGroup.fromJson(item),
  ];

  @override
  Future<void> changeLeader(OfficialGroup group, String code) =>
      _api.put<Object?>('$_groups/${group.id}/leader', {'code': code});

  @override
  Future<void> pauseGroup(OfficialGroup group, String reason) =>
      _api.post<Object?>('$_groups/${group.id}/pause', {
        'reason': reason,
        'version': group.version,
      });

  @override
  Future<void> resumeGroup(OfficialGroup group) => _api.post<Object?>(
    '$_groups/${group.id}/resumption',
    {'version': group.version},
  );

  @override
  Future<ClearanceDesk> clearances() async =>
      ClearanceDesk.fromJson(await _api.get(_clearances));

  @override
  Future<void> clearVolunteer(
    String code,
    Risk risk,
    String basis,
    DateTime until,
  ) => _api.post<Object?>(_clearances, {
    'code': code,
    'risk': risk.code,
    'basis': basis,
    'until': toIsoDay(until),
  });

  @override
  Future<void> revokeClearance(Clearance clearance) =>
      _api.delete('$_clearances/${clearance.accountId}/${clearance.risk.code}');

  @override
  Future<List<OfficeEvent>> events() async => [
    for (final item in await _list(_events)) OfficeEvent.fromJson(item),
  ];

  @override
  Future<void> saveEvent(OfficeEvent event, EventDetails details) =>
      _api.put<Object?>('$_events/${event.id}', {
        'title': details.title,
        'description': details.description,
        'place': details.place,
        'startsAt': details.startsAt,
        'endsAt': details.endsAt,
        'audience': details.forCommunity ? 'COMMUNITY' : 'PUBLIC',
        'signUp': details.signUp,
        'capacity': details.capacity,
        'version': event.version,
      });

  @override
  Future<void> publishEvent(OfficeEvent event) => _api.post<Object?>(
    '$_events/${event.id}/publication',
    {'version': event.version},
  );

  @override
  Future<void> cancelEvent(OfficeEvent event) => _api.post<Object?>(
    '$_events/${event.id}/cancellation',
    {'version': event.version},
  );

  @override
  Future<void> giveRole(
    OfficePerson person,
    ChurchRole role, {
    ChurchScope? scope,
    DateTime? lastDay,
  }) => _api.post<Object?>('$_accounts/${person.id}/roles', {
    'role': role.code,
    'scopeId': scope?.id,
    'lastDay': _day(lastDay),
  });

  @override
  Future<void> takeRole(OfficePerson person, HeldRole held) =>
      _api.delete('$_accounts/${person.id}/roles/${held.id}');

  @override
  Future<List<ChurchScope>> scopes() async => [
    for (final item in await _list('$_admin/scopes'))
      ChurchScope.fromJson(item),
  ];

  @override
  Future<FoundRecords> records(String name) async {
    final found = await _api.get<Map<String, dynamic>>(
      '$_records?name=${Uri.encodeQueryComponent(name)}&page=0',
    );
    return FoundRecords(
      total: found['total'] as int,
      items: [
        for (final item in found['items'] as List<dynamic>)
          ListedRecord.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<PersonFile> personFile(String recordId) async =>
      PersonFile.fromJson(await _api.get('$_records/$recordId'));
}
