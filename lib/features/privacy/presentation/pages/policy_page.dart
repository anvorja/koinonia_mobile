import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dates/church_dates.dart';
import '../../../../core/widgets/async_section.dart';
import '../../../../core/widgets/sub_page.dart';
import '../providers/privacy_providers.dart';

class PolicyPage extends ConsumerWidget {
  const PolicyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(policyProvider);
    // Long and legal: smaller than the rest of the app, and it still grows with
    // the text size of the phone.
    final small = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(fontSize: 13, height: 1.5);
    final policy = value.value;
    return SubPage(
      title: policy?.title ?? 'Política de datos',
      description: policy == null
          ? null
          : 'Versión ${policy.version}, publicada el '
                '${formatDate(toChurchTime(policy.publishedAt))}.',
      children: [
        if (policy != null)
          for (final (title, body) in policy.sections) ...[
            Semantics(
              header: true,
              child: Text(
                title,
                style: small?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(body, style: small),
            const SizedBox(height: 16),
          ]
        else if (value.error case final error? when !value.isLoading)
          ErrorNotice(
            error: error,
            onRetry: () => ref.invalidate(policyProvider),
          )
        else
          const LoadingNotice(),
      ],
    );
  }
}
