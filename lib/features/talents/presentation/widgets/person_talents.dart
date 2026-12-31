import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../privacy/domain/entities/community_person.dart';
import '../providers/talents_providers.dart';
import 'ask_contact.dart';
import 'talent_facts.dart';

/// On the profile of someone. Without talents, or without permission, there is
/// nothing to say.
class PersonTalents extends ConsumerWidget {
  const PersonTalents({super.key, required this.person, required this.own});

  final CommunityPerson person;
  final bool own;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final talents = ref.watch(personTalentsProvider(person.accountId)).value;
    if (talents == null || talents.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        const SectionTitle('Talentos'),
        Panel(
          children: [
            for (final talent in talents)
              Padding(
                key: ValueKey(talent.id),
                padding: AppTheme.blockPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    TalentFacts(talent: talent),
                    if (!own) ...[
                      if (!ref.watch(watchingProvider))
                        AskContact(talent: talent, name: person.name),
                      TextButton(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => context.go(
                          '/perfil/seguridad/denunciar?de=${person.accountId}'
                          '&talento=${talent.id}',
                        ),
                        child: Text(
                          'Denunciar este talento',
                          semanticsLabel:
                              'Denunciar este talento: ${talent.about.title}',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
