import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Scrollable page with the title first and pull to refresh when it applies.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.title,
    this.description,
    this.onRefresh,
    this.greeting = false,
    this.action,
    required this.children,
  });

  final String title;
  final String? description;
  final Future<void> Function()? onRefresh;

  /// The title greets instead of naming the page, so it stays small.
  final bool greeting;

  /// At the right of the title.
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        style: greeting
            ? theme.textTheme.titleLarge
            : theme.textTheme.headlineLarge,
      ),
    );
    final list = ListView(
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        if (action case final action?)
          Row(
            children: [
              Expanded(child: heading),
              action,
            ],
          )
        else
          heading,
        if (description != null) ...[
          const SizedBox(height: 4),
          Text(
            description!,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 24),
        ...children,
      ],
    );
    return SafeArea(
      bottom: false,
      child: onRefresh == null
          ? list
          : RefreshIndicator(onRefresh: onRefresh!, child: list),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
    ),
  );
}

/// Flat surface that groups rows, separated by thin lines.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerLowest,
    borderRadius: AppTheme.panelShape,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const Divider(indent: 16, endIndent: 16),
          child,
        ],
      ],
    ),
  );
}
