import 'package:flutter/material.dart';

/// Shown over the data that were just kept.
class SavedNotice extends StatelessWidget {
  const SavedNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: true,
        child: Row(
          children: [
            Icon(Icons.check_circle, color: theme.colorScheme.secondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Datos guardados',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
