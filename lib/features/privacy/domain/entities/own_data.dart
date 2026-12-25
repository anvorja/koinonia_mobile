DateTime? _day(Object? text) =>
    text == null ? null : DateTime.parse(text as String);

/// What the person writes about themselves.
class PersonalData {
  const PersonalData({
    this.phone,
    this.neighborhood,
    this.about,
    this.birthDate,
  });

  factory PersonalData.fromJson(Map<String, dynamic> json) => PersonalData(
    phone: json['phone'] as String?,
    neighborhood: json['neighborhood'] as String?,
    about: json['about'] as String?,
    birthDate: _day(json['birthDate']),
  );

  final String? phone;
  final String? neighborhood;
  final String? about;
  final DateTime? birthDate;
}

/// What the church confirmed. The person reads it and may ask for changes.
class OfficialRecord {
  const OfficialRecord({
    required this.legalName,
    required this.membership,
    this.birthDate,
    this.attendingSince,
    this.memberSince,
    this.baptizedOn,
  });

  factory OfficialRecord.fromJson(Map<String, dynamic> json) => OfficialRecord(
    legalName: json['legalName'] as String,
    membership: switch (json['membership']) {
      'NEWCOMER' => 'Nuevo congregante',
      'RECOGNIZED' => 'Congregante',
      'MEMBER' => 'Miembro',
      'INACTIVE' => 'Inactivo',
      _ => 'Otra',
    },
    birthDate: _day(json['birthDate']),
    attendingSince: _day(json['attendingSince']),
    memberSince: _day(json['memberSince']),
    baptizedOn: _day(json['baptizedOn']),
  );

  final String legalName;
  final String membership;
  final DateTime? birthDate;
  final DateTime? attendingSince;
  final DateTime? memberSince;
  final DateTime? baptizedOn;
}

enum RequestKind {
  correction('CORRECTION', 'Corregir un dato'),
  deletion('DELETION', 'Borrar mis datos');

  const RequestKind(this.code, this.label);

  final String code;
  final String label;
}

class DataRequest {
  const DataRequest({
    required this.title,
    required this.message,
    required this.state,
    this.answer,
  });

  factory DataRequest.fromJson(Map<String, dynamic> json) => DataRequest(
    title:
        RequestKind.values
            .where((kind) => kind.code == json['kind'])
            .firstOrNull
            ?.label ??
        'Solicitud',
    message: json['message'] as String,
    state: switch (json['status']) {
      'ACCEPTED' => 'Aceptada',
      'REJECTED' => 'No aceptada',
      _ => 'En espera de respuesta',
    },
    answer: json['answer'] as String?,
  );

  final String title;
  final String message;
  final String state;
  final String? answer;
}

class OwnData {
  const OwnData({
    this.personal,
    this.official,
    this.requests = const [],
    this.hiddenReason,
    this.preview = const [],
  });

  factory OwnData.fromJson(Map<String, dynamic> json) {
    final community = json['community'] as Map<String, dynamic>;
    final year = community['memberSinceYear'];
    return OwnData(
      personal: switch (json['personal']) {
        final Map<String, dynamic> data => PersonalData.fromJson(data),
        _ => null,
      },
      official: switch (json['official']) {
        final Map<String, dynamic> data => OfficialRecord.fromJson(data),
        _ => null,
      },
      requests: [
        for (final item in json['requests'] as List<dynamic>)
          DataRequest.fromJson(item as Map<String, dynamic>),
      ],
      hiddenReason: switch (json['visibility']) {
        'VISIBLE' => null,
        'NOT_VERIFIED' =>
          'Todavía nadie te ve: la iglesia debe verificar tu cuenta primero.',
        'BIRTH_DATE_MISSING' =>
          'Todavía nadie te ve: escribe tu fecha de nacimiento en «Tus '
              'datos».',
        'UNDERAGE' =>
          'Nadie te ve: no mostramos perfiles de personas menores de 18 años.',
        _ => 'Nadie de la comunidad puede ver tu perfil.',
      },
      preview: [
        community['displayName'] as String? ?? 'Sin nombre',
        ?community['about'] as String?,
        if (community['neighborhood'] case final String name) 'Barrio $name',
        if (community['member'] == true)
          year == null ? 'Miembro' : 'Miembro desde $year',
        if (community['baptized'] == true) 'Bautismo confirmado por la iglesia',
      ],
    );
  }

  final PersonalData? personal;
  final OfficialRecord? official;
  final List<DataRequest> requests;

  /// Why nobody sees this person; null when the community does.
  final String? hiddenReason;

  /// Lines that the community reads, the name first.
  final List<String> preview;
}
