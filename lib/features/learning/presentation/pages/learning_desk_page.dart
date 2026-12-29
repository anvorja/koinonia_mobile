import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/confirm_button.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/sub_page.dart';
import '../../../office/domain/entities/office_work.dart';
import '../../../office/presentation/widgets/action_button.dart';
import '../../../office/presentation/widgets/office_gate.dart';
import '../../../office/presentation/widgets/text_action.dart';
import '../../../sharing/presentation/widgets/sharing_block.dart'
    show SharingBlock, goStyle;
import '../../domain/entities/learning.dart';
import '../providers/learning_providers.dart';
import '../widgets/guest_list.dart';
import '../widgets/learning_words.dart';

class LearningDeskPage extends StatelessWidget {
  const LearningDeskPage({super.key});

  @override
  Widget build(BuildContext context) => OfficeGate(
    title: OfficeWork.learning.label,
    allowed: OfficeWork.learning.isFor,
    builder: (_) => const _Desk(),
  );
}

class _Desk extends ConsumerWidget {
  const _Desk();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(learningBoardProvider);
    void again() => ref.invalidate(learningBoardProvider);
    return SubPage(
      title: OfficeWork.learning.label,
      description:
          'Comprueba que todo sea gratis, que no se venda nada y que el lugar '
          'no sea una casa.',
      onRefresh: () async => again(),
      children: switch (reading.value) {
        final board? => _lists(board),
        null when reading.hasError && !reading.isLoading => [
          ErrorNotice(error: reading.error!, onRetry: again),
        ],
        null => const [LoadingNotice()],
      },
    );
  }

  List<Widget> _lists(LearningBoard board) {
    List<Widget> list(String title, String empty, List<Widget> items) => [
      SectionTitle(title),
      if (items.isEmpty) Text(empty) else Panel(children: items),
      const SizedBox(height: 28),
    ];
    List<Widget> proposals({required bool waiting}) => [
      for (final each in board.proposals)
        if (each.waiting == waiting)
          _Proposal(key: ValueKey((each.id, each.version)), proposal: each),
    ];
    return [
      ...list(
        'Por revisar',
        'No hay nada por revisar.',
        proposals(waiting: true),
      ),
      ...list(
        'Publicados',
        'Todavía no hay nada publicado.',
        proposals(waiting: false),
      ),
      ...list('Mentorías', 'No hay mentorías en curso.', [
        for (final each in board.mentorings)
          _Watched(key: ValueKey(each.id), mentoring: each),
      ]),
    ];
  }
}

class _Proposal extends StatelessWidget {
  const _Proposal({super.key, required this.proposal});

  final Proposal proposal;

  @override
  Widget build(BuildContext context) {
    final Proposal(:name, :workshop, :waiting, :signedUp) = proposal;
    return SharingBlock(
      title: workshop == null ? 'Mentor: $name' : 'Taller: $name',
      standing: workshop == null
          ? Area.describe(proposal.areas)
          : sayWhen(workshop),
      facts: [
        if (workshop != null) ...[
          'Lo enseña ${proposal.host}',
          'Lugar: ${workshop.place}',
        ],
        proposal.about,
        if (proposal.minors)
          'Incluye menores. Solo se publica si un pastor autorizó a esta '
              'persona.',
        if (workshop == null)
          'Personas a la vez: ${proposal.places}.'
        else
          'Cupos: ${workshop.capacity}.'
              '${waiting ? '' : ' Inscritos: $signedUp.'}',
        if (proposal.own) reviewedByOther,
      ],
      actions: [
        if (signedUp > 0) GuestList(workshopId: proposal.id, byOffice: true),
        if (!proposal.own) ...[
          if (waiting)
            ActionButton(
              label: 'Publicar',
              style: goStyle(),
              onPressed: () => changeLearning(
                context,
                (learning) => learning.publish(proposal),
              ),
            ),
          TextAction(
            removes: !waiting,
            label: waiting ? 'No publicar' : 'Retirar',
            field: waiting ? 'Por qué no se publica' : 'Por qué se retira',
            help: workshop != null && !waiting
                ? 'Lo leen quien enseña y los inscritos.'
                : 'Lo lee quien lo propuso.',
            maxLength: 300,
            send: 'Enviar',
            onSend: (reason) => changeLearning(
              context,
              (learning) => learning.refuse(proposal, reason),
            ),
          ),
        ],
      ],
    );
  }
}

class _Watched extends StatelessWidget {
  const _Watched({super.key, required this.mentoring});

  final WatchedMentoring mentoring;

  @override
  Widget build(BuildContext context) => SharingBlock(
    title: '${mentoring.mentor} acompaña a ${mentoring.person}',
    standing: switch (mentoring.endsOn) {
      final day? => 'Hasta el ${formatDate(day)}',
      null => 'Todavía no se ponen de acuerdo',
    },
    facts: [
      mentoring.topic,
      if (mentoring.minor)
        'Es para un menor que ${mentoring.person} representa.',
      if (mentoring.paused)
        'En pausa: el mentor no tiene autorización vigente para menores.',
      if (mentoring.own) reviewedByOther,
    ],
    actions: [
      if (!mentoring.own)
        ConfirmButton(
          removes: true,
          label: 'Detener',
          message:
              'La mentoría termina, dejan de ver los teléfonos y les avisamos '
              'a los dos.',
          confirmLabel: 'Sí, detenerla',
          onConfirm: () => changeLearning(
            context,
            (learning) => learning.stop(mentoring.id),
          ),
        ),
    ],
  );
}
