import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A section title that opens its page, with a few words below.
class SectionLink extends StatelessWidget {
  const SectionLink({
    super.key,
    required this.title,
    required this.onTap,
    this.text,
  });

  final String title;
  final VoidCallback onTap;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      header: true,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.controlShape,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(title, style: theme.textTheme.headlineSmall),
                      if (text case final text?)
                        Text(
                          text,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: quiet,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.chevron_right, color: quiet),
            ],
          ),
        ),
      ),
    );
  }
}
