import '../../../../core/dates/church_dates.dart';
import '../../domain/entities/own_data.dart';

/// Only what the church has filled in.
List<(String, String)> recordRows(OfficialRecord record) => [
  for (final (name, value) in [
    ('Nombre completo', record.legalName),
    ('Relación con la iglesia', record.membership),
    ('Fecha de nacimiento', _date(record.birthDate)),
    (
      'Edad',
      record.ageGroup == null
          ? null
          : '${_years(record.age)} (${record.ageGroup})',
    ),
    ('Próximo cumpleaños', _date(record.nextBirthday)),
    ('Asiste desde', _date(record.attendingSince)),
    ('Años congregándose', _years(record.yearsAttending)),
    ('Miembro desde', _date(record.memberSince)),
    ('Antigüedad como miembro', _years(record.yearsAsMember)),
    ('Bautismo', _date(record.baptizedOn) ?? record.baptism),
    ('Sede', record.campus),
    ('Correo', record.email),
    ('Barrio', record.neighborhood),
    ('Dirección', record.address),
    ('Ocupación', record.occupation),
  ])
    if (value != null && value.isNotEmpty) (name, value),
];

String? _date(DateTime? day) => day == null ? null : formatDate(day);

String? _years(int? count) => switch (count) {
  null => null,
  0 => 'Menos de un año',
  1 => '1 año',
  _ => '$count años',
};
