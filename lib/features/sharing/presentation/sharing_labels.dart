import '../../../core/dates/church_dates.dart';
import '../domain/entities/sharing.dart';

String describeDays(Days days) => days.first == days.last
    ? formatDate(days.first)
    : '${formatDate(days.first)} a ${formatDate(days.last)}';

String describeGift(OwnGift gift) => switch (gift.state) {
  GiftState.waiting => 'La oficina lo está leyendo',
  GiftState.returned => 'No se pudo recibir: ${gift.reason}',
  GiftState.handed => 'Ya se entregó. ¡Gracias por dar!',
  _ => gift.atChurch ? 'Ya está en la iglesia' : 'Llévalo a la iglesia',
};

String describeNeed(OwnNeed need) => switch (need.state) {
  NeedState.waiting => 'La oficina lo está mirando',
  NeedState.assigned =>
    need.ready
        ? 'Ya puedes recogerlo en la iglesia'
        : 'Hay algo para ti. Te avisamos cuando puedas recogerlo',
  NeedState.handed => 'La oficina dice que ya lo recibiste',
  NeedState.confirmed => 'Ya lo recibiste',
  NeedState.declined =>
    'Por ahora no podemos ayudarte con esto: ${need.reason}',
};

String describeThing(OwnThing thing) => switch (thing.state) {
  ThingState.waiting => 'La oficina lo está leyendo',
  ThingState.available => 'La comunidad lo puede pedir',
  ThingState.returned => 'No se pudo publicar: ${thing.reason}',
  ThingState.withdrawn => 'Lo retiraste',
};

String describeLoan(Loan loan, {required bool lending}) {
  final Loan(:other, :iSaid, :otherSaid) = loan;
  return switch (loan.state) {
    LoanState.asked =>
      lending ? 'Espera tu respuesta' : 'Espera la respuesta del dueño',
    LoanState.accepted when iSaid => 'Falta que $other confirme que se entregó',
    LoanState.accepted when otherSaid =>
      '$other dice que ya se entregó. Confírmalo tú también',
    LoanState.accepted => 'Aceptado. Acuerden dónde entregarlo',
    LoanState.lent when iSaid => 'Falta que $other confirme que se devolvió',
    LoanState.lent when otherSaid =>
      '$other dice que ya se devolvió. Confírmalo tú también',
    LoanState.lent => lending ? 'Lo tiene $other' : 'Lo tienes tú',
    LoanState.back => 'Terminado',
    LoanState.declined => 'No se pudo prestar',
    LoanState.cancelled => 'Cancelado',
  };
}
