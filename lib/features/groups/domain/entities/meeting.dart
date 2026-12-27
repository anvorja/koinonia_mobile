class Meeting {
  const Meeting({
    required this.day,
    required this.time,
    this.topic,
    this.cancelled = false,
    this.going,
    this.replies,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) => Meeting(
    day: DateTime.parse(json['day'] as String),
    time: json['time'] as String,
    topic: json['topic'] as String?,
    cancelled: json['cancelled'] == true,
    going: json['going'] as bool?,
    replies: switch (json['replies']) {
      final Map<String, dynamic> replies => MeetingReplies.fromJson(replies),
      _ => null,
    },
  );

  /// A calendar day, without hour.
  final DateTime day;

  /// HH:mm in the time of the church.
  final String time;
  final String? topic;
  final bool cancelled;

  /// What this person said. Null when nothing.
  final bool? going;

  /// Only for the leader.
  final MeetingReplies? replies;
}

class MeetingReplies {
  const MeetingReplies({this.going = const [], this.notGoing = const []});

  factory MeetingReplies.fromJson(Map<String, dynamic> json) => MeetingReplies(
    going: [...(json['going'] as List<dynamic>).cast<String>()],
    notGoing: [...(json['notGoing'] as List<dynamic>).cast<String>()],
  );

  final List<String> going;
  final List<String> notGoing;
}

class MeetingAgenda {
  const MeetingAgenda({
    required this.meetings,
    this.leading = false,
    this.member = false,
  });

  factory MeetingAgenda.fromJson(Map<String, dynamic> json) => MeetingAgenda(
    meetings: [
      for (final item in json['meetings'] as List<dynamic>)
        Meeting.fromJson(item as Map<String, dynamic>),
    ],
    leading: json['leading'] == true,
    member: json['member'] == true,
  );

  final List<Meeting> meetings;
  final bool leading;

  /// May say whether they go.
  final bool member;
}

/// What the leader decides for one day.
class MeetingPlan {
  const MeetingPlan({
    required this.day,
    required this.time,
    this.topic = '',
    this.cancelled = false,
  });

  final DateTime day;
  final String time;
  final String topic;
  final bool cancelled;

  Map<String, Object?> toJson() => {
    'time': time,
    'topic': topic,
    'cancelled': cancelled,
  };
}
