import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/widgets/watch_notice.dart';
import '../../../privacy/domain/entities/privacy.dart';
import '../../../privacy/presentation/providers/privacy_providers.dart';
import '../../../privacy/presentation/widgets/ask_to_keep.dart';
import '../../domain/entities/learning.dart';
import '../providers/learning_providers.dart';
import '../widgets/mentor_tile.dart';
import '../widgets/mentoring_tile.dart';
import '../widgets/own_mentor_offer.dart';
import '../widgets/workshop_form.dart';
import '../widgets/workshop_tile.dart';

class LearningPage extends ConsumerWidget {
  const LearningPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(learningProvider);
    void again() => ref.invalidate(learningProvider);
    return SubPage(
      title: 'Talleres y mentorías',
      description:
          'Aprende de otras personas o enseña lo que sabes. Todo es gratis.',
      onRefresh: () async => again(),
      children: switch (reading.value) {
        final learning? when ref.watch(watchingProvider) => [
          const WatchNotice(here: true),
          _Watched(learning),
        ],
        Learning(needsAdult: true) => const [
          Text(
            'Los talleres y las mentorías son para mayores de edad, y a los '
            'menores los inscribe el adulto que los representa. Si eres '
            'adulto, escribe tu fecha de nacimiento en «Tus datos».',
          ),
        ],
        final learning? when learning.needsConsent => [_Permission(learning)],
        final learning? => [_Content(learning)],
        null when reading.hasError && !reading.isLoading => [
          ErrorNotice(error: reading.error!, onRetry: again),
        ],
        null => const [LoadingNotice()],
      },
    );
  }
}

/// What is published, without signing up nor teaching.
class _Watched extends StatelessWidget {
  const _Watched(this.learning);

  final Learning learning;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionTitle('Talleres'),
      if (learning.workshops.isEmpty)
        const Text('Todavía no hay talleres publicados.')
      else
        Panel(
          children: [
            for (final each in learning.workshops)
              WorkshopTile(
                key: ValueKey(each.id),
                workshop: each,
                minors: const [],
                mayTeachMinors: false,
                watched: true,
              ),
          ],
        ),
      const SizedBox(height: 28),
      const SectionTitle('Mentores'),
      if (learning.mentors.isEmpty)
        const Text('Todavía no hay mentores.')
      else
        Panel(
          children: [
            for (final each in learning.mentors)
              MentorTile(
                key: ValueKey(each.id),
                mentor: each,
                minors: const [],
                watched: true,
              ),
          ],
        ),
    ],
  );
}

class _Permission extends ConsumerWidget {
  const _Permission(this.learning);

  final Learning learning;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final privacy = ref.watch(privacyProvider);
    return switch (privacy.value) {
      final choices? when choices.isGiven(Purpose.personalData) => _Content(
        learning,
      ),
      final choices? => AskToKeep(
        why:
            'Para guardar tus inscripciones y tus mentorías, primero danos '
            'permiso.',
        privacy: choices,
      ),
      null when privacy.hasError && !privacy.isLoading => ErrorNotice(
        error: privacy.error!,
        onRetry: () => ref.invalidate(privacyProvider),
      ),
      null => const LoadingNotice(),
    };
  }
}

class _Content extends StatefulWidget {
  const _Content(this.learning);

  final Learning learning;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  bool _proposing = false;

  @override
  Widget build(BuildContext context) {
    final Learning(:minors, :mayTeachMinors) = widget.learning;
    final learning = widget.learning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (learning.mentorings.isNotEmpty) ...[
          const SectionTitle('Tus mentorías'),
          Panel(
            children: [
              for (final each in learning.mentorings)
                MentoringTile(
                  key: ValueKey((each.id, each.version)),
                  mentoring: each,
                ),
            ],
          ),
          const SizedBox(height: 28),
        ],
        const SectionTitle('Talleres'),
        if (learning.workshops.isEmpty)
          const Text('Todavía no hay talleres. Propón el primero.')
        else
          Panel(
            children: [
              for (final each in learning.workshops)
                WorkshopTile(
                  key: ValueKey((each.id, each.version)),
                  workshop: each,
                  minors: minors,
                  mayTeachMinors: mayTeachMinors,
                ),
            ],
          ),
        const SizedBox(height: 16),
        if (_proposing)
          WorkshopForm(
            mayTeachMinors: mayTeachMinors,
            onClose: () {
              if (mounted) setState(() => _proposing = false);
            },
          )
        else
          OutlinedButton(
            onPressed: () => setState(() => _proposing = true),
            child: const Text('Proponer un taller'),
          ),
        const SizedBox(height: 28),
        const SectionTitle('Mentores'),
        const Text(
          'Un mentor te acompaña por unas semanas en estudio, trabajo u '
          'oficios. No reemplaza la consejería de un pastor ni a un '
          'profesional de la salud.',
        ),
        const SizedBox(height: 16),
        if (learning.mentors.isEmpty)
          const Text('Todavía no hay mentores.')
        else
          Panel(
            children: [
              for (final each in learning.mentors)
                MentorTile(
                  key: ValueKey(each.id),
                  mentor: each,
                  minors: minors,
                ),
            ],
          ),
        const SizedBox(height: 16),
        OwnMentorOffer(offer: learning.offer, mayTeachMinors: mayTeachMinors),
      ],
    );
  }
}
