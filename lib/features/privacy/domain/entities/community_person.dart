/// What the community reads about a person.
class CommunityPerson {
  const CommunityPerson({
    required this.accountId,
    required this.name,
    this.about,
    this.facts = const [],
  });

  factory CommunityPerson.fromJson(Map<String, dynamic> json) {
    final year = json['memberSinceYear'];
    return CommunityPerson(
      accountId: json['accountId'] as String,
      name: json['displayName'] as String? ?? 'Sin nombre',
      about: json['about'] as String?,
      facts: [
        if (json['neighborhood'] case final String name) 'Barrio $name',
        if (json['member'] == true)
          year == null ? 'Miembro' : 'Miembro desde $year',
        if (json['baptized'] == true) 'Bautismo confirmado por la iglesia',
      ],
    );
  }

  final String accountId;
  final String name;
  final String? about;
  final List<String> facts;

  /// Whether it is the account with this code, which is the end of its id.
  bool hasCode(String code) =>
      accountId.toUpperCase().endsWith(code.toUpperCase());
}
