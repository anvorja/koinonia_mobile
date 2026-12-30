import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/section_link.dart';
import '../providers/welcome_providers.dart';
import '../widgets/church_details.dart';
import '../widgets/fold.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PageBody(
      title: 'Primeros Pasos',
      description:
          'Conoce la iglesia a tu ritmo. No necesitas una cuenta para leer '
          'esto.',
      onRefresh: () async => ref
        ..invalidate(welcomeContentsProvider)
        ..invalidate(churchProvider),
      children: [
        AsyncSection(
          value: ref.watch(welcomeContentsProvider),
          empty: 'Estamos preparando esta sección.',
          onRetry: () => ref.invalidate(welcomeContentsProvider),
          builder: (contents) => Panel(
            children: [
              for (final content in contents)
                Fold(
                  title: content.title,
                  summary: content.summary,
                  text: content.body,
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        switch (ref.watch(churchProvider)) {
          AsyncValue(value: final church?) => ChurchDetails(church),
          AsyncValue(:final error?, isLoading: false) => ErrorNotice(
            error: error,
            onRetry: () => ref.invalidate(churchProvider),
          ),
          _ => const LoadingNotice(),
        },
        const SizedBox(height: 28),
        SectionLink(
          title: 'Te acompañamos',
          text:
              'Si vienes por primera vez, alguien puede recibirte y '
              'acompañarte.',
          onTap: () => context.go('/inicio/acompanamiento'),
        ),
      ],
    );
  }
}
