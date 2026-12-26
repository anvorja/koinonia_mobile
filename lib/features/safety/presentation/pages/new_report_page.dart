import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/sub_page.dart';
import '../providers/safety_providers.dart';
import '../widgets/emergency_lines.dart';
import '../widgets/report_form.dart';

class NewReportPage extends ConsumerWidget {
  const NewReportPage({super.key, this.personId});

  final String? personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = personId;
    final person = id == null ? null : ref.watch(communityPersonProvider(id));
    return SubPage(
      title: 'Hacer una denuncia',
      description: 'La lee el equipo de la iglesia que cuida a la comunidad.',
      children: [
        const EmergencyLines(),
        if (person != null && person.isLoading && !person.hasValue)
          const LoadingNotice()
        else
          // Without the profile, the person can still be described.
          ReportForm(about: person?.value),
      ],
    );
  }
}
