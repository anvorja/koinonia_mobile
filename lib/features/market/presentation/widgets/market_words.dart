import '../../../../core/dates/church_dates.dart';
import '../../domain/entities/market.dart';

/// What an ad says, the same for the community, its owner and the office.
List<String?> adFacts(AdDetails ad) => [
  ad.about,
  if (ad.isJob) ...[
    'Contrata: ${ad.employer}',
    'Barrio: ${ad.neighborhood}',
    'Horario: ${ad.schedule}',
    'Contrato: ${ad.contract?.label}',
    'Pago: ${ad.pay}',
  ] else ...[
    'Barrio: ${ad.neighborhood}',
    'Modalidad: ${ad.paid ?? false ? 'pagado' : 'voluntario, sin cobro'}',
    if (ad.contact case final contact?) 'Contacto: $contact',
  ],
];

String countApplications(int total) =>
    total == 1 ? '1 persona se postuló.' : '$total personas se postularon.';

String sayOwnState(OwnAd ad) => switch (ad) {
  OwnAd(status: AdState.waiting) => 'La oficina lo está revisando.',
  OwnAd(status: AdState.rejected) => 'No se publicó. Motivo: ${ad.answer}',
  OwnAd(status: AdState.closed, :final answer?) =>
    'La oficina lo retiró. Motivo: $answer',
  OwnAd(status: AdState.closed) => 'Cerrado.',
  OwnAd(lapsed: true) => 'Ya no se muestra, porque pasó su plazo.',
  OwnAd(:final lastDay?) => 'Publicado hasta el ${formatDate(lastDay)}.',
  _ => 'Publicado.',
};
