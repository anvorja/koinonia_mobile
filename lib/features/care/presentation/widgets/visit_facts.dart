import 'package:flutter/material.dart';

import '../../../../core/dates/church_dates.dart';
import '../../domain/entities/care.dart';

/// When it is and who goes.
class VisitFacts extends StatelessWidget {
  const VisitFacts({super.key, required this.visit, this.title});

  final CareVisit visit;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final when = '${formatDate(visit.day)}, ${describeHour(visit.at)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          title == null ? when : '$title: $when',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Text('Van: ${visit.companions.join(', ')}'),
      ],
    );
  }
}
