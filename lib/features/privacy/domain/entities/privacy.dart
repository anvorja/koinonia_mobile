/// Each permission that a person can turn on. The server may add others, which
/// this version ignores.
enum Purpose {
  personalData(
    'PERSONAL_DATA',
    'Guardar mis datos',
    'La iglesia conserva lo que escribes en «Tus datos». Lo ven tú y las '
        'personas autorizadas de la iglesia.',
  ),
  churchContact(
    'CHURCH_CONTACT',
    'Que la iglesia me contacte',
    'Pueden llamarte o escribirte al teléfono que dejaste.',
  ),
  communityProfile(
    'COMMUNITY_PROFILE',
    'Mostrar mi perfil',
    'Las personas verificadas ven tu nombre y tu presentación.',
  ),
  communityNeighborhood(
    'COMMUNITY_NEIGHBORHOOD',
    'Mostrar mi barrio',
    'Solo el nombre del barrio. Tu dirección nunca se muestra.',
  ),
  communityMembership(
    'COMMUNITY_MEMBERSHIP',
    'Mostrar mi membresía y mi bautismo',
    'Solo lo que confirmó la iglesia: si eres miembro, desde qué año y si te '
        'bautizaste.',
  ),
  communityTalents(
    'COMMUNITY_TALENTS',
    'Mostrar mis talentos',
    'Las personas verificadas encuentran lo que escribes en «Tus talentos» y '
        'pueden pedirte contacto. Tu teléfono no se muestra.',
  ),
  communityNearby(
    'COMMUNITY_NEARBY',
    'Aparecer en Cerca de Ti',
    'Las personas verificadas que viven cerca ven tu nombre y un punto '
        'aproximado en el mapa, movido unos 40 metros, a veces más y a veces '
        'menos. Nunca tu casa ni tu dirección.',
  ),
  assistant(
    'ASSISTANT',
    'Preguntar al asistente',
    'Lo que escribes se envía a la empresa que responde: Anthropic, en Estados '
        'Unidos, o DeepSeek, en China. No enviamos tu nombre ni tus datos '
        'guardados.',
  );

  const Purpose(this.code, this.title, this.text);

  static Purpose? of(Object? code) =>
      values.where((purpose) => purpose.code == code).firstOrNull;

  final String code;
  final String title;
  final String text;
}

class Choice {
  const Choice({
    required this.purpose,
    required this.forCommunity,
    this.given = false,
    this.needsRenewal = false,
    this.requires,
  });

  static Choice? fromJson(Map<String, dynamic> json) {
    final purpose = Purpose.of(json['purpose']);
    return purpose == null
        ? null
        : Choice(
            purpose: purpose,
            forCommunity: json['audience'] == 'COMMUNITY',
            given: json['status'] == 'GIVEN',
            needsRenewal: json['status'] == 'RENEWAL_NEEDED',
            requires: Purpose.of(json['requires']),
          );
  }

  final Purpose purpose;
  final bool forCommunity;
  final bool given;
  final bool needsRenewal;
  final Purpose? requires;
}

class Privacy {
  const Privacy({required this.policyVersion, required this.choices});

  factory Privacy.fromJson(Map<String, dynamic> json) => Privacy(
    policyVersion: json['policyVersion'] as int?,
    choices: [
      for (final item in json['choices'] as List<dynamic>)
        ?Choice.fromJson(item as Map<String, dynamic>),
    ],
  );

  /// Null while the church has not published a policy.
  final int? policyVersion;
  final List<Choice> choices;

  bool isGiven(Purpose purpose) =>
      choices.any((choice) => choice.purpose == purpose && choice.given);

  /// What must be turned on before this one, if anything.
  Purpose? missingFor(Choice choice) => switch (choice.requires) {
    final parent? when !isGiven(parent) => parent,
    _ => null,
  };
}

class Policy {
  const Policy({
    required this.version,
    required this.title,
    required this.body,
    required this.publishedAt,
  });

  factory Policy.fromJson(Map<String, dynamic> json) => Policy(
    version: json['version'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
    publishedAt: DateTime.parse(json['publishedAt'] as String),
  );

  final int version;
  final String title;
  final String body;
  final DateTime publishedAt;

  /// Each section is a title in its first line and the text below.
  List<(String, String)> get sections => [
    for (final section in body.split(RegExp(r'\n{2,}')))
      switch (section.split('\n')) {
        [final title, ...final text] => (title, text.join('\n')),
        [] => ('', ''),
      },
  ];
}
