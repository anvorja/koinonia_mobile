import '../domain/entities/volunteering.dart';

/// Where this person stands, or null when they have not offered themselves.
String? describeStanding(Service service) =>
    switch ((service.ended, service.status)) {
      (ServiceState.cancelled, _) => 'Se canceló: ${service.endedWhy ?? ''}',
      (null, OfferStatus.assigned) => 'Estás sirviendo aquí',
      (_, OfferStatus.assigned) => 'Serviste aquí. Ya terminó',
      (null, OfferStatus.asked) => 'Te ofreciste. Aún no responden',
      (null, OfferStatus.declined) => 'Por ahora no te necesitan aquí',
      (null, null) => null,
      _ => 'Ya no recibe personas',
    };

String describeService(OrganizedService service) {
  final people =
      '${service.assigned} de ${service.about.capacity} cupos ocupados';
  return switch (service.state) {
    ServiceState.open => people,
    ServiceState.closed => 'Cerrado. $people',
    ServiceState.cancelled => 'Cancelado: ${service.endedWhy ?? ''}',
  };
}
