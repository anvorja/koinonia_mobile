import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/family_providers.dart';
import '../widgets/family_needs.dart';
import '../widgets/household_section.dart';
import '../widgets/minors_section.dart';
import '../widgets/past_section.dart';
import '../widgets/relatives_section.dart';

class FamilyPage extends ConsumerWidget {
  const FamilyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(familyProvider);
    final family = value.value;
    final code = ref.watch(authControllerProvider).value?.code ?? '';
    return SubPage(
      title: 'Familia y hogar',
      description:
          'Tus familiares, con quién vives y los menores que representas.',
      onRefresh: () async => ref.invalidate(familyProvider),
      children: [
        if (family == null)
          value.hasError && !value.isLoading
              ? ErrorNotice(
                  error: value.error!,
                  onRetry: () => ref.invalidate(familyProvider),
                )
              : const LoadingNotice()
        else ...[
          if (family.needs case final need?)
            FamilyNeeds(need: need)
          else
            Text.rich(
              TextSpan(
                text: 'Tu código es ',
                children: [
                  TextSpan(
                    text: code,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(
                    text: '. Dáselo solo a quien quieras que te agregue.',
                  ),
                ],
              ),
            ),
          if (family.ready || family.relatives.isNotEmpty)
            RelativesSection(family: family),
          if (family.ready ||
              family.home != null ||
              family.invitations.isNotEmpty)
            HouseholdSection(family: family),
          if (family.ready || family.minors.isNotEmpty)
            MinorsSection(family: family),
          if (family.past.isNotEmpty) PastSection(past: family.past),
        ],
      ],
    );
  }
}
