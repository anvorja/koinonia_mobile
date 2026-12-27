import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../talents/presentation/providers/talents_providers.dart';
import '../providers/safety_providers.dart';
import '../widgets/emergency_lines.dart';
import '../widgets/report_form.dart';

class NewReportPage extends ConsumerWidget {
  const NewReportPage({super.key, this.personId, this.talentId});

  final String? personId;
  final String? talentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = personId;
    final person = id == null ? null : ref.watch(communityPersonProvider(id));
    final talents = id == null || talentId == null
        ? null
        : ref.watch(personTalentsProvider(id));
    return SubPage(
      title: 'Hacer una denuncia',
      description: 'La lee el equipo de la iglesia que cuida a la comunidad.',
      children: [
        const EmergencyLines(),
        if ([
          person,
          talents,
        ].any((each) => each != null && each.isLoading && !each.hasValue))
          const LoadingNotice()
        else
          // Without the profile, the person can still be described.
          ReportForm(
            about: person?.value,
            talent: talents?.value
                ?.where((each) => each.id == talentId)
                .firstOrNull,
          ),
      ],
    );
  }
}
