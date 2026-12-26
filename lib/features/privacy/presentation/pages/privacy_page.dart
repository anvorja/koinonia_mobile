import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/own_data.dart';
import '../../domain/entities/privacy.dart';
import '../providers/privacy_providers.dart';
import '../widgets/consent_tile.dart';
import '../widgets/policy_button.dart';

class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(privacyProvider);
    final own = ref.watch(ownDataProvider);
    return SubPage(
      title: 'Privacidad',
      description:
          'Todo empieza apagado. Puedes usar la aplicación sin activar nada y '
          'cambiar de opinión cuando quieras.',
      children: [
        if (value.value case final privacy?) ...[
          if (privacy.policyVersion == null)
            const Text(
              'Todavía no puedes activar estos permisos: la iglesia no ha '
              'publicado su política de datos.',
            )
          else
            const PolicyButton(),
          const SizedBox(height: 40),
          for (final (forCommunity, title) in const [
            (false, 'Con la iglesia'),
            (true, 'Con la comunidad'),
          ]) ...[
            SectionTitle(title),
            _choices(privacy, forCommunity),
            const SizedBox(height: 40),
          ],
          const SectionTitle('Así te ve la comunidad'),
          if (own.value case final data?)
            _Preview(data: data)
          else if (own.error case final error? when !own.isLoading)
            ErrorNotice(
              error: error,
              onRetry: () => ref.invalidate(ownDataProvider),
            )
          else
            const LoadingNotice(),
        ] else if (value.error case final error? when !value.isLoading)
          ErrorNotice(
            error: error,
            onRetry: () => ref.invalidate(privacyProvider),
          )
        else
          const LoadingNotice(),
      ],
    );
  }

  Widget _choices(Privacy privacy, bool forCommunity) => Panel(
    children: [
      for (final choice in privacy.choices)
        if (choice.forCommunity == forCommunity)
          ConsentTile(
            key: ValueKey(choice.purpose),
            privacy: privacy,
            choice: choice,
          ),
    ],
  );
}

/// Built by the server with the same rules that others get.
class _Preview extends StatelessWidget {
  const _Preview({required this.data});

  final OwnData data;

  @override
  Widget build(BuildContext context) {
    if (data.hiddenReason case final reason?) return Text(reason);
    final person = data.community;
    if (person == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Panel(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(person.name, style: text.titleMedium),
              for (final line in [?person.about, ...person.facts])
                Text(line, style: text.bodyLarge),
            ],
          ),
        ),
        ListTile(
          title: Text('Abrir tu perfil', style: text.titleMedium),
          trailing: const Icon(Icons.chevron_right),
          contentPadding: const EdgeInsets.fromLTRB(20, 6, 12, 6),
          onTap: () => context.push('/perfil/personas/${person.accountId}'),
        ),
      ],
    );
  }
}
