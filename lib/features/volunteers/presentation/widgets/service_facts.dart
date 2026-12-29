import 'package:flutter/material.dart';

import '../../domain/entities/volunteering.dart';

/// What to do, when and where.
class ServiceFacts extends StatelessWidget {
  const ServiceFacts({super.key, required this.about, required this.risk});

  final ServiceAbout about;
  final Risk risk;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Text(about.tasks),
      Text('Cuándo: ${about.schedule}'),
      Text('Dónde: ${about.place}'),
      if (about.needs case final needs?) Text('Qué se necesita: $needs'),
      if (risk != Risk.none)
        Text(
          'Tarea delicada: ${risk.label.toLowerCase()}. La autoriza un pastor.',
        ),
    ],
  );
}
