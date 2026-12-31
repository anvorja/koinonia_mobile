import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/section_link.dart';
import '../../../agenda/presentation/providers/events_providers.dart';
import '../../../agenda/presentation/widgets/event_list.dart';
import '../../../auth/domain/entities/account.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/second_factor_notice.dart';
import '../../../auth/presentation/widgets/sign_in_button.dart';
import '../../../auth/presentation/widgets/technical_notice.dart';
import '../../../emergency/presentation/providers/emergency_providers.dart';
import '../../../emergency/presentation/widgets/emergency_notice.dart';
import '../../../family/presentation/providers/family_providers.dart';
import '../../../family/presentation/widgets/family_notice.dart';
import '../../../notices/presentation/providers/notices_providers.dart';
import '../../../notices/presentation/widgets/notice_bell.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/review_record_notice.dart';
import '../../../profile/presentation/widgets/account_error.dart';
import '../../../profile/presentation/widgets/profile_name_form.dart';
import '../../../talents/presentation/providers/talents_providers.dart';
import '../../../talents/presentation/widgets/contacts_notice.dart';
import '../../../verification/presentation/providers/declaration_providers.dart';
import '../../../verification/presentation/widgets/verification_notice.dart';
import '../../../visits/presentation/providers/visits_providers.dart';
import '../../../visits/presentation/widgets/assigned_visits_notice.dart';
import '../../../welcome/presentation/providers/welcome_providers.dart';
import '../../../welcome/presentation/widgets/office_notice.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final account = auth.value;
    final name = account?.displayName;
    if (account case Account(technical: true)) {
      return PageBody(
        greeting: true,
        action: const NoticeBell(),
        title: name == null ? 'Hola' : 'Hola, $name',
        onRefresh: () async => ref
          ..invalidate(authControllerProvider)
          ..invalidate(inboxProvider)
          ..invalidate(churchProvider),
        children: [
          if (account.secondFactorNeeded) ...[
            const SecondFactorNotice(),
            const SizedBox(height: 28),
          ],
          const OfficeNotice(),
          const TechnicalNotice(),
          const SizedBox(height: 28),
          for (final (title, text, path) in const [
            (
              'Administración',
              'Lo que espera una respuesta de la iglesia.',
              '/perfil/administracion',
            ),
            (
              'Oración',
              'Las peticiones que la comunidad lee ahora.',
              '/inicio/oracion',
            ),
            (
              'Cerca de Ti',
              'Quienes aceptaron aparecer en el mapa.',
              '/inicio/cerca',
            ),
            (
              'Grupos en hogares',
              'Los que reciben personas en una casa.',
              '/inicio/grupos',
            ),
            (
              'Voluntariado',
              'Lo que hace falta en los ministerios.',
              '/inicio/voluntariado',
            ),
            (
              'Transporte',
              'Los viajes a los encuentros.',
              '/inicio/transporte',
            ),
            (
              'Donaciones y préstamos',
              'Las cosas que se dan y se prestan.',
              '/inicio/donaciones',
            ),
            (
              'Emergencias',
              'Lo que la iglesia avisa cuando pasa algo grave.',
              '/inicio/emergencias',
            ),
            (
              'Talleres y mentorías',
              'Lo que las personas enseñan.',
              '/inicio/talleres',
            ),
            (
              'Emprendimientos y empleos',
              'Los anuncios publicados.',
              '/inicio/emprendimientos',
            ),
            (
              'Himnario',
              'Los himnos que cantamos los domingos.',
              '/inicio/himnario',
            ),
            (
              'Asistente',
              'Prueba lo que responde sobre Koinonía y la iglesia.',
              '/inicio/asistente',
            ),
          ])
            SectionLink(
              title: title,
              text: text,
              onTap: () => context.go(path),
            ),
        ],
      );
    }
    return PageBody(
      greeting: true,
      action: account == null ? null : const NoticeBell(),
      title: name == null ? 'Te damos la bienvenida' : 'Hola, $name',
      description: name == null
          ? 'Conoce la iglesia y acércate cuando quieras.'
          : 'Qué bueno encontrarnos de nuevo.',
      onRefresh: () async {
        // The office may have verified the account in the meantime.
        if (auth.hasError || account?.communityAccess == false) {
          ref.invalidate(authControllerProvider);
        }
        try {
          ref
            ..invalidate(reviewPendingProvider)
            ..invalidate(ownDeclarationProvider)
            ..invalidate(waitingContactsProvider)
            ..invalidate(waitingFamilyProvider)
            ..invalidate(assignedVisitsProvider)
            ..invalidate(emergenciesProvider)
            ..invalidate(emergencyTasksProvider)
            ..invalidate(inboxProvider)
            ..invalidate(churchProvider)
            ..invalidate(eventsProvider);
          await ref.read(eventsProvider.future);
        } on Exception {
          // The list itself explains the failure.
        }
      },
      children: [
        if (auth.hasError && !auth.isLoading) ...[
          AccountError(auth.error!),
          const SizedBox(height: 28),
        ] else if (auth.hasValue && account == null) ...[
          const _VisitorWelcome(),
          const SizedBox(height: 28),
        ] else if (account != null && name == null) ...[
          const _AskName(),
          const SizedBox(height: 28),
        ],
        if (account case Account(communityAccess: true))
          const EmergencyNotice(),
        if (account case Account(secondFactorNeeded: true)) ...[
          const SecondFactorNotice(),
          const SizedBox(height: 28),
        ],
        const OfficeNotice(),
        if (account != null) const ReviewRecordNotice(),
        if (account case Account(communityAccess: true)) ...[
          const AssignedVisitsNotice(),
          const ContactsNotice(),
          const FamilyNotice(),
        ],
        if (account case Account(
          communityAccess: false,
          secondFactorNeeded: false,
        ))
          const VerificationNotice(),
        SectionLink(
          title: 'Próximos encuentros',
          onTap: () => context.go('/agenda'),
        ),
        const SizedBox(height: 8),
        const EventList(limit: 3),
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 12),
        // Without a connection it is not known who is there, and what was
        // saved can still be read.
        if (account != null || auth.hasError) ...[
          SectionLink(
            title: 'Himnario',
            text:
                'Los himnos que cantamos los domingos, para buscarlos por '
                'número o título.',
            onTap: () => context.go('/inicio/himnario'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
        ],
        SectionLink(
          title: 'Qué se necesita hoy',
          text:
              'Alimentos, ropa, aseo y otras cosas que puedes llevar a la '
              'iglesia para quien las necesita.',
          onTap: () => context.go('/inicio/se-necesita'),
        ),
        if (account != null) ...[
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Te acompañamos',
            text:
                'Si eres nuevo en la iglesia o vienes por primera vez, alguien '
                'puede recibirte y acompañarte.',
            onTap: () => context.go('/inicio/acompanamiento'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Oración',
            text:
                'Escribe una petición y elige quién la lee: solo tú, los '
                'pastores o la comunidad.',
            onTap: () => context.go('/inicio/oracion'),
          ),
        ],
        if (account case Account(communityAccess: true)) ...[
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Grupos en hogares',
            text:
                'Lee la Biblia y ora con otras personas en una casa de tu '
                'barrio. Puedes entrar a un grupo o proponer uno.',
            onTap: () => context.go('/inicio/grupos'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Voluntariado',
            text:
                'Mira qué hace falta en los ministerios de la iglesia y '
                'ofrécete a servir.',
            onTap: () => context.go('/inicio/voluntariado'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Transporte',
            text:
                'Pide un cupo en el carro de alguien de la comunidad para ir '
                'a un encuentro.',
            onTap: () => context.go('/inicio/transporte'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Donaciones y préstamos',
            text:
                'Da lo que ya no usas, pide lo que te hace falta y presta o '
                'pide prestado.',
            onTap: () => context.go('/inicio/donaciones'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Cerca de Ti',
            text:
                'Mira quién de la comunidad vive en tu cuadra o en tu barrio. '
                'En el mapa nadie ve la casa de nadie.',
            onTap: () => context.go('/inicio/cerca'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Talleres y mentorías',
            text:
                'Aprende de otras personas o enseña lo que sabes. Todo es '
                'gratis.',
            onTap: () => context.go('/inicio/talleres'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Emprendimientos y empleos',
            text:
                'Conoce lo que hace la comunidad, o publica tu emprendimiento '
                'o un empleo.',
            onTap: () => context.go('/inicio/emprendimientos'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Emergencias',
            text:
                'Si pasa algo grave, aquí dices si estás bien, pides ayuda o '
                'la ofreces.',
            onTap: () => context.go('/inicio/emergencias'),
          ),
        ],
        if (account != null) ...[
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          SectionLink(
            title: 'Asistente',
            text:
                'Pregunta cómo usar Koinonía, a qué hora hay culto o quién ve '
                'tus datos.',
            onTap: () => context.go('/inicio/asistente'),
          ),
        ],
        if (account case Account(
          communityAccess: false,
          secondFactorNeeded: false,
        )) ...[
          const SizedBox(height: 28),
          const SectionTitle('Todo a su tiempo'),
          const Text(
            'El directorio de la comunidad se abre cuando la iglesia confirma '
            'tu identidad. Mientras tanto puedes leer Primeros Pasos y venir a '
            'los encuentros abiertos. Si te dieron un código de invitación, '
            'escríbelo en tu perfil.',
          ),
        ],
      ],
    );
  }
}

class _VisitorWelcome extends StatelessWidget {
  const _VisitorWelcome();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppTheme.brand,
      borderRadius: AppTheme.panelShape,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Es tu primera vez aquí?',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(color: AppTheme.onBrand),
        ),
        const SizedBox(height: 8),
        const Text(
          'Te contamos cómo es una visita, cuándo nos reunimos y en qué '
          'creemos.',
          style: TextStyle(color: AppTheme.onBrandQuiet),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.go,
                foregroundColor: AppTheme.onGo,
              ),
              onPressed: () => context.go('/primeros-pasos'),
              child: const Text('Conocer la iglesia'),
            ),
            SignInButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.brand,
                foregroundColor: AppTheme.onBrand,
                side: const BorderSide(color: AppTheme.onBrandQuiet),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          SignInButton.codeNotice,
          style: TextStyle(color: AppTheme.onBrandQuiet),
        ),
      ],
    ),
  );
}

class _AskName extends StatelessWidget {
  const _AskName();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: AppTheme.panelShape,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¿Cómo quieres que te llamemos?',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        const ProfileNameForm(),
      ],
    ),
  );
}
