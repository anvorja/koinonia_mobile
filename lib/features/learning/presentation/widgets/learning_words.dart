import '../../../../core/dates/church_dates.dart';
import '../../domain/entities/learning.dart';

const reviewedByOther = 'Es tuyo. Lo atiende otra persona de la oficina.';

String sayWhen(WorkshopDetails details) {
  final WorkshopDetails(:start, :end) = details;
  String moment(DateTime at) =>
      '${formatDay(at).toLowerCase()}, ${formatTime(at)}';
  return formatDate(toChurchTime(start)) == formatDate(toChurchTime(end))
      ? '${formatDay(start)}, de ${formatTime(start)} a ${formatTime(end)}'
      : 'Desde ${moment(start)}, hasta ${moment(end)}';
}
