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
    final text = Theme.of(context).textTheme;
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
            Semantics(header: true, child: Text(title, style: text.titleLarge)),
            const SizedBox(height: 8),
            Text(body, style: text.bodyLarge?.copyWith(height: 1.6)),
            const SizedBox(height: 28),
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
