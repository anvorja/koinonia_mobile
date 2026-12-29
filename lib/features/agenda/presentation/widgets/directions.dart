import 'package:flutter/material.dart';

import '../../../../core/widgets/outside_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../domain/entities/church_event.dart';

const churchAddress = 'Carrera 4 # 16-71';

/// Where the church is, with the way there in Google Maps.
class WhereWeAre extends StatelessWidget {
  const WhereWeAre({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionTitle('Dónde estamos'),
      const Text('Primera Iglesia Bautista de Cali'),
      const Text('$churchAddress, Cali'),
      const SizedBox(height: 12),
      DirectionsButton(wayTo(churchAddress)),
    ],
  );
}

class DirectionsButton extends StatelessWidget {
  const DirectionsButton(this.link, {super.key});

  final String link;

  @override
  Widget build(BuildContext context) => OutsideButton(
    label: 'Cómo llegar',
    link: link,
    failure: 'No pudimos abrir Google Maps.',
  );
}

/// From where the phone is, which only Google Maps knows. With its name, the
/// church is found better than with its address alone.
String wayTo(String address) => Uri.https('www.google.com', '/maps/dir/', {
  'api': '1',
  'destination': address == churchAddress
      ? 'Primera Iglesia Bautista de Cali, $address, Cali, Colombia'
      : '$address, Cali, Colombia',
}).toString();

/// Null when it was cancelled or has no street address, such as «Salón de
/// jóvenes».
String? directionsTo(ChurchEvent event) {
  // The street, without what comes after it: «Carrera 4 # 16-71, templo».
  final address = event.place?.split(',').first.trim();
  return event.cancelled || address == null || !_street.hasMatch(address)
      ? null
      : wayTo(address);
}

final _street = RegExp(
  r'^(calle|carrera|avenida|diagonal|transversal|cl|cra|cr|kr|av)\b.*\d',
  caseSensitive: false,
);
