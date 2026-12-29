import 'package:flutter/material.dart';

import '../../../../core/widgets/check_field.dart';
import '../../../../core/widgets/choice_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/entities/newcomer.dart';

/// How to reach someone new, and what they would like.
class ReachFields extends StatelessWidget {
  const ReachFields({
    super.key,
    required this.channelLabel,
    required this.interestsLabel,
    required this.channel,
    required this.phone,
    required this.interests,
    required this.onChannel,
    required this.onInterests,
  });

  final String channelLabel;
  final String interestsLabel;
  final Channel? channel;
  final TextEditingController phone;
  final Set<Interest> interests;
  final ValueChanged<Channel?> onChannel;
  final ValueChanged<Set<Interest>> onInterests;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ChoiceField<Channel>(
        label: channelLabel,
        value: channel,
        options: {for (final each in Channel.values) each: each.label},
        onChanged: onChannel,
      ),
      if (channel != null && channel != Channel.inPerson)
        LabeledField(
          label: 'Teléfono',
          controller: phone,
          maxLength: 20,
          keyboardType: TextInputType.phone,
          help: 'Lo ve solo quien acompaña.',
        ),
      FieldLabel(interestsLabel),
      for (final each in Interest.values)
        CheckField(
          label: each.label,
          value: interests.contains(each),
          onChanged: (checked) => onInterests(
            checked ? {...interests, each} : interests.difference({each}),
          ),
        ),
      const SizedBox(height: 16),
    ],
  );
}
