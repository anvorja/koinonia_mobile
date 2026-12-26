import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../domain/entities/contact.dart';
import '../providers/talents_providers.dart';
import '../widgets/contact_tile.dart';

class ContactsPage extends ConsumerWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SubPage(
    title: 'Contactos',
    description:
        'Quién te escribió y a quién le escribiste. Tu teléfono solo lo ve '
        'quien tú decidas.',
    onRefresh: () async => ref.invalidate(contactsProvider),
    children: [
      AsyncSection<Contact>(
        value: ref.watch(contactsProvider),
        empty:
            'Todavía no hay solicitudes. Para escribirle a alguien, búscalo en '
            'Talentos.',
        onRetry: () => ref.invalidate(contactsProvider),
        builder: (contacts) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (title, waiting) in const [
              ('Esperan tu respuesta', true),
              ('Las demás', false),
            ])
              if (contacts.where((each) => each.waitsForMe == waiting).toList()
                  case final group when group.isNotEmpty) ...[
                SectionTitle(title),
                Panel(
                  children: [
                    for (final contact in group)
                      ContactTile(key: ValueKey(contact.id), contact: contact),
                  ],
                ),
                const SizedBox(height: 40),
              ],
          ],
        ),
      ),
      Text(
        'No envíes dinero por adelantado ni compartas claves. Si algo te '
        'incomoda, abre el perfil de la persona para denunciarla o bloquearla.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}
