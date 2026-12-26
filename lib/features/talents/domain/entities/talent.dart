enum TalentKind {
  profession('PROFESSION', 'Profesión', provable: true),
  trade('TRADE', 'Oficio', provable: true),
  talent('TALENT', 'Talento'),
  interest('INTEREST', 'Interés');

  const TalentKind(this.code, this.label, {this.provable = false});

  final String code;
  final String label;

  /// A document can prove it.
  final bool provable;
}

enum TalentCategory {
  homeRepair('HOME_REPAIR', 'Hogar y reparaciones'),
  technology('TECHNOLOGY', 'Tecnología'),
  education('EDUCATION', 'Enseñanza'),
  health('HEALTH', 'Salud'),
  music('MUSIC', 'Música'),
  arts('ARTS', 'Arte y diseño'),
  food('FOOD', 'Cocina'),
  business('BUSINESS', 'Negocios y contabilidad'),
  legal('LEGAL', 'Asuntos legales'),
  transport('TRANSPORT', 'Transporte'),
  care('CARE', 'Cuidado de personas'),
  beauty('BEAUTY', 'Belleza'),
  other('OTHER', 'Otra área');

  const TalentCategory(this.code, this.label);

  final String code;
  final String label;
}

enum Terms {
  notOffered(
    'NOT_OFFERED',
    'No lo ofrezco por ahora',
    'No lo ofrece por ahora',
  ),
  volunteer('VOLUNTEER', 'Como voluntario', 'Lo ofrece como voluntario'),
  paid('PAID', 'Con pago', 'Lo ofrece con pago'),
  both(
    'BOTH',
    'Con pago o como voluntario',
    'Lo ofrece con pago o como voluntario',
  );

  const Terms(this.code, this.label, this.offer);

  final String code;
  final String label;

  /// The same, read by someone else.
  final String offer;
}

/// What a person says about themselves.
class TalentDraft {
  const TalentDraft({
    required this.kind,
    required this.category,
    required this.title,
    this.description,
    this.terms = Terms.notOffered,
  });

  factory TalentDraft.fromJson(Map<String, dynamic> json) => TalentDraft(
    kind: TalentKind.values.firstWhere(
      (each) => each.code == json['kind'],
      orElse: () => TalentKind.talent,
    ),
    category: TalentCategory.values.firstWhere(
      (each) => each.code == json['category'],
      orElse: () => TalentCategory.other,
    ),
    title: json['title'] as String,
    description: json['description'] as String?,
    terms: Terms.values.firstWhere(
      (each) => each.code == json['terms'],
      orElse: () => Terms.notOffered,
    ),
  );

  final TalentKind kind;
  final TalentCategory category;
  final String title;
  final String? description;
  final Terms terms;

  Map<String, Object?> toJson() => {
    'kind': kind.code,
    'category': category.code,
    'title': title,
    'description': description,
    'terms': terms.code,
  };
}

/// What the community sees.
class Talent {
  const Talent({required this.id, required this.about, this.verified = false});

  factory Talent.fromJson(Map<String, dynamic> json) => Talent(
    id: json['id'] as String,
    about: TalentDraft.fromJson(json),
    verified: json['verified'] == true,
  );

  final String id;
  final TalentDraft about;

  /// The church saw a document.
  final bool verified;
}

enum Review { none, asked, verified, rejected }

class OwnTalent {
  const OwnTalent({
    required this.id,
    required this.about,
    required this.version,
    this.review = Review.none,
    this.answer,
  });

  factory OwnTalent.fromJson(Map<String, dynamic> json) => OwnTalent(
    id: json['id'] as String,
    about: TalentDraft.fromJson(json),
    version: json['version'] as int,
    review: switch (json['review']) {
      'ASKED' => Review.asked,
      'VERIFIED' => Review.verified,
      'REJECTED' => Review.rejected,
      _ => Review.none,
    },
    answer: json['answer'] as String?,
  );

  final String id;
  final TalentDraft about;
  final int version;
  final Review review;

  /// Why the church could not confirm it.
  final String? answer;

  bool get canAskReview =>
      about.kind.provable &&
      (review == Review.none || review == Review.rejected);

  String? get reviewText => switch (review) {
    Review.none => null,
    Review.asked =>
      'La iglesia debe revisar tu documento. Llévalo a la secretaría.',
    Review.verified => 'Documento revisado por la iglesia',
    Review.rejected => 'La iglesia no pudo comprobarlo: ${answer ?? ''}',
  };
}

class OwnTalents {
  const OwnTalents({required this.shown, required this.talents});

  /// Whether the community sees them now.
  final bool shown;
  final List<OwnTalent> talents;
}

class FoundTalent {
  const FoundTalent({
    required this.talent,
    required this.accountId,
    required this.name,
    this.neighborhood,
  });

  factory FoundTalent.fromJson(Map<String, dynamic> json) => FoundTalent(
    talent: Talent.fromJson(json['talent'] as Map<String, dynamic>),
    accountId: json['accountId'] as String,
    name: json['displayName'] as String? ?? 'Sin nombre',
    neighborhood: json['neighborhood'] as String?,
  );

  final Talent talent;
  final String accountId;
  final String name;
  final String? neighborhood;
}

class TalentPage {
  const TalentPage({required this.found, this.next});

  final List<FoundTalent> found;

  /// Where the next page starts; null when there is nothing else.
  final String? next;
}

typedef TalentFilters = ({
  String text,
  TalentCategory? category,
  TalentKind? kind,
  Terms? terms,
  String neighborhood,
});

const TalentFilters noFilters = (
  text: '',
  category: null,
  kind: null,
  terms: null,
  neighborhood: '',
);
