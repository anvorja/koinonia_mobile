import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../talents/presentation/widgets/person_talents.dart';
import '../providers/safety_providers.dart';
import '../widgets/person_actions.dart';

/// What the community sees of a person, and how to stay safe from them.
class CommunityPersonPage extends ConsumerWidget {
  const CommunityPersonPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(communityPersonProvider(id));
    final account = ref.watch(authControllerProvider).value;
    final text = Theme.of(context).textTheme;
    final person = value.value;
    if (person == null) {
      return SubPage(
        title: 'Perfil de la comunidad',
        children: [
          if (value.error case final error? when !value.isLoading)
            ErrorNotice(
              error: error,
              onRetry: () => ref.invalidate(communityPersonProvider(id)),
            )
          else
            const LoadingNotice(),
        ],
      );
    }
    final own = account != null && person.hasCode(account.code);
    return SubPage(
      title: person.name,
      children: [
        for (final line in [?person.about, ...person.facts])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(line, style: text.bodyLarge),
          ),
        PersonTalents(person: person, own: own),
        const SizedBox(height: 24),
        Panel(
          children: [
            Padding(
              padding: AppTheme.blockPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Qué revisó la iglesia',
                      style: text.titleMedium,
                    ),
                  ),
                  const Text(
                    'La iglesia verificó que esta cuenta es de quien dice ser. '
                    'Eso no garantiza cómo actúa.',
                  ),
                  const Text(
                    'No envíes dinero ni claves a nadie que te lo pida por '
                    'aquí. Si algo te incomoda, denúncialo.',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        if (own)
          const Text(
            'Así te ve la comunidad. Solo pueden abrir esta página las '
            'personas verificadas.',
          )
        else
          PersonActions(person: person),
      ],
    );
  }
}
