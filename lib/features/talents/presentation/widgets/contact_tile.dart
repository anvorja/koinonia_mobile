import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../domain/entities/contact.dart';
import '../providers/talents_providers.dart';
import 'answer_contact.dart';
import 'service_result.dart';

class ContactTile extends ConsumerWidget {
  const ContactTile({super.key, required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final accepted = contact.status == ContactStatus.accepted;
    final container = ProviderScope.containerOf(context, listen: false);
    Future<void> end() async {
      try {
        await container.read(talentsRepositoryProvider).end(contact.id);
      } finally {
        container.invalidate(contactsProvider);
      }
    }

    return Padding(
      padding: AppTheme.blockPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(contact.name, style: theme.textTheme.titleMedium),
          Text(contact.state, style: theme.textTheme.labelLarge),
          Text(
            '${contact.sent ? 'Le escribiste' : 'Te escribió'} por '
            '«${contact.talent}» el '
            '${formatDate(toChurchTime(contact.askedAt))}.',
            style: quiet,
          ),
          Text(contact.message),
          if (contact.answer case final answer?)
            Text('Respuesta: $answer', style: theme.textTheme.labelLarge),
          if (contact.phone case final phone?) _Phone(phone: phone),
          if (accepted) ...[
            if (contact.phone == null)
              Text(
                contact.accountId == null
                    ? 'Ya no muestra su perfil en la comunidad.'
                    : 'No comparte su teléfono.',
                style: quiet,
              ),
            Text(
              contact.sharing
                  ? 'Esta persona ve tu teléfono.'
                  : 'Esta persona no ve tu teléfono.',
              style: quiet,
            ),
          ],
          if (contact.hasResult) ServiceResult(contact: contact),
          const SizedBox(height: 6),
          if (contact.waitsForMe) AnswerContact(contact: contact),
          if (contact.sent && contact.status == ContactStatus.pending)
            ConfirmButton(
              removes: true,
              label: 'Retirar solicitud',
              message: '${contact.name} ya no podrá responderte.',
              confirmLabel: 'Sí, retirar',
              onConfirm: end,
            ),
          if (accepted)
            ConfirmButton(
              removes: true,
              label: 'Terminar contacto',
              message:
                  'Ninguno de los dos verá el teléfono del otro. Si alguien ya '
                  'lo anotó, no podemos borrarlo de allí.',
              confirmLabel: 'Sí, terminar',
              onConfirm: end,
            ),
          if (contact.accountId case final id?)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
                textStyle: theme.textTheme.labelLarge,
              ),
              onPressed: () => context.push('/talentos/personas/$id'),
              child: Text('Ver el perfil de ${contact.name}'),
            ),
        ],
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    children: [
      Text(phone, style: Theme.of(context).textTheme.titleMedium),
      OutlinedButton(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          await Clipboard.setData(ClipboardData(text: phone));
          messenger.showSnackBar(
            const SnackBar(content: Text('Copiaste el número')),
          );
        },
        child: const Text('Copiar número'),
      ),
    ],
  );
}
