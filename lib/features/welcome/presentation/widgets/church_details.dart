import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/outside_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../agenda/presentation/widgets/directions.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/church.dart';
import '../providers/welcome_providers.dart';
import 'fold.dart';
import 'office_notice.dart';

/// When the church meets, how to reach it and what it believes.
class ChurchDetails extends StatelessWidget {
  const ChurchDetails(this.church, {super.key});

  final Church church;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionTitle('Cuándo nos reunimos'),
      Panel(children: [for (final day in church.schedule) _Day(day)]),
      const SizedBox(height: 28),
      const WhereWeAre(),
      const SizedBox(height: 28),
      const SectionTitle('Secretaría'),
      if (church.closures.isNotEmpty) ...[
        ClosuresCard(church.closures),
        const SizedBox(height: 12),
      ],
      if (church.hours.isEmpty)
        const Text(
          'La secretaría todavía no ha publicado su horario. Llama o escribe '
          'antes de venir.',
        )
      else
        Panel(
          children: [
            for (final (:days, :time) in church.hours) _Hours(days, time),
          ],
        ),
      const SizedBox(height: 28),
      const SectionTitle('Escríbenos y síguenos'),
      Panel(
        children: [
          _Way(
            icon: Icons.call_outlined,
            label: 'Teléfono',
            value: church.phone,
            link: 'tel:+57${_digits(church.phone)}',
          ),
          _Way(
            icon: Icons.chat_outlined,
            label: 'WhatsApp',
            value: church.whatsapp,
            link: 'https://wa.me/${_digits(church.whatsapp)}',
          ),
          _Way(
            icon: Icons.mail_outlined,
            label: 'Correo',
            value: church.email,
            link: 'mailto:${church.email}',
          ),
        ],
      ),
      const SizedBox(height: 20),
      Text(
        'En Facebook están las prédicas y «Palabra y Café», el devocional '
        'diario del pastor ${church.pastor}.',
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (:name, :link) in church.networks)
            OutsideButton(
              label: name,
              link: link,
              failure: 'No pudimos abrir $name.',
            ),
          OutsideButton(
            label: 'Página web',
            link: church.website,
            failure: 'No pudimos abrir la página.',
          ),
        ],
      ),
      const _Group(),
      const _Pastor(),
      if (church.about.isNotEmpty) ...[
        const SizedBox(height: 28),
        const SectionTitle('Quiénes somos'),
        Panel(
          children: [
            for (final (:title, :text) in church.about) _About(title, text),
          ],
        ),
      ],
      const SizedBox(height: 28),
      const SectionTitle('En qué creemos'),
      const Text('Principios espirituales distintivos de los bautistas.'),
      const SizedBox(height: 12),
      Panel(
        children: [
          for (final each in church.principles)
            Fold(
              title: each.title,
              summary: 'Principio ${each.kind.toLowerCase()}. ${each.verse}',
              text: each.text,
            ),
        ],
      ),
    ],
  );
}

String _digits(String number) => number.replaceAll(RegExp(r'\D'), '');

class _Day extends StatelessWidget {
  const _Day(this.day);

  final ChurchDay day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.rowPadding.add(
        const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(day.day, style: theme.textTheme.titleMedium),
          for (final (:name, :time) in day.meetings)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(child: Text(name)),
                Text(
                  time,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours(this.days, this.time);

  final String days;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: AppTheme.rowPadding.add(
        const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(days, style: theme.textTheme.titleMedium),
          Text(
            time,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About(this.title, this.text);

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppTheme.rowPadding.add(const EdgeInsets.symmetric(vertical: 12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        // It may have the address of the live service.
        SelectableText(text),
      ],
    ),
  );
}

class _Way extends StatelessWidget {
  const _Way({
    required this.icon,
    required this.label,
    required this.value,
    required this.link,
  });

  final IconData icon;
  final String label;
  final String value;
  final String link;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } on Exception {
      // Said below.
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No hay una aplicación para abrirlo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(value),
    subtitle: Text(label),
    onTap: () => _open(context),
  );
}

class _Group extends ConsumerWidget {
  const _Group();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final link = ref.watch(churchGroupProvider).value;
    if (link == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Grupo de WhatsApp de la iglesia'),
          const Text(
            'Un administrador del grupo aprueba las solicitudes. Las demás '
            'personas del grupo verán tu número de celular.',
          ),
          const SizedBox(height: 12),
          OutsideButton(label: 'Pedir entrar al grupo', link: link),
        ],
      ),
    );
  }
}

/// Anyone may ask for it, but the pastor decides when.
class _Pastor extends ConsumerWidget {
  const _Pastor();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authControllerProvider).value?.technical ?? false) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Hablar con un pastor'),
          const Text(
            'Puedes pedirlo aquí: escribe una petición, cuenta que quieres '
            'hablar con un pastor y cómo llamarte, y elige «Los pastores». '
            'Solo la leen ellos.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Es una solicitud, no una cita segura: el pastor responde según su '
            'tiempo. Lo mejor es acercarte a la oficina o a la secretaría de '
            'la iglesia, o llamar antes. Si estás en peligro, llama al 123.',
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.go('/inicio/oracion/mias'),
            child: const Text('Escribir a los pastores'),
          ),
        ],
      ),
    );
  }
}
