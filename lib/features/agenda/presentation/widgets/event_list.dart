import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../domain/entities/church_event.dart';
import '../providers/events_providers.dart';
import 'directions.dart';
import 'sign_up.dart';

/// Upcoming events grouped by day, or only the first [limit].
class EventList extends ConsumerWidget {
  const EventList({super.key, this.limit});

  final int? limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncSection(
    value: ref.watch(eventsProvider),
    empty: 'Todavía no hay encuentros publicados.',
    onRetry: () => ref.invalidate(eventsProvider),
    builder: (events) {
      final shown = limit == null ? events : events.take(limit!).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final day in groupByDay(shown, (event) => event.startsAt)) ...[
            Semantics(
              header: true,
              child: Text(
                formatDay(day.first.startsAt),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Panel(children: [for (final event in day) _EventRow(event)]),
            const SizedBox(height: 20),
          ],
        ],
      );
    },
  );
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.event);

  final ChurchEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final time = Text(
      formatTime(event.startsAt),
      style: theme.textTheme.labelLarge?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (event.cancelled)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: StatusTag('Cancelado'),
          ),
        Text(
          event.title,
          style: event.cancelled
              ? theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  decoration: TextDecoration.lineThrough,
                )
              : theme.textTheme.titleMedium,
        ),
        if (event.place case final place?) Text(place, style: secondary),
        if (event.description case final description?) ...[
          const SizedBox(height: 4),
          Text(description, style: secondary),
        ],
        if (event.communityOnly) ...[
          const SizedBox(height: 4),
          Text(
            'Solo para la comunidad',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ],
    );
    // With very large text the time goes above, so the title keeps its room.
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 21;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: largeText
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [time, const SizedBox(height: 4), details],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 88,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: time,
                        ),
                      ),
                      Expanded(child: details),
                    ],
                  ),
          ),
          if (directionsTo(event) case final link?)
            Padding(
              padding: EdgeInsets.only(left: largeText ? 0 : 88, top: 12),
              child: DirectionsButton(link),
            ),
          Padding(
            padding: EdgeInsets.only(left: largeText ? 0 : 88),
            child: SignUp(event),
          ),
        ],
      ),
    );
  }
}
