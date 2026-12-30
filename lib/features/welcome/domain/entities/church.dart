/// How to reach the church, when it meets and what it believes.
class Church {
  const Church({
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.website,
    required this.networks,
    required this.pastor,
    required this.schedule,
    required this.principles,
  });

  factory Church.fromJson(Map<String, dynamic> json) => Church(
    phone: json['phone'] as String,
    whatsapp: json['whatsapp'] as String,
    email: json['email'] as String,
    website: json['website'] as String,
    networks: [
      for (final each in json['networks'] as List<dynamic>)
        (name: each['name'] as String, link: each['link'] as String),
    ],
    pastor: json['pastor'] as String,
    schedule: [
      for (final day in json['schedule'] as List<dynamic>)
        ChurchDay.fromJson(day as Map<String, dynamic>),
    ],
    principles: [
      for (final each in json['principles'] as List<dynamic>)
        Principle.fromJson(each as Map<String, dynamic>),
    ],
  );

  final String phone;
  final String whatsapp;
  final String email;
  final String website;
  final List<({String name, String link})> networks;
  final String pastor;
  final List<ChurchDay> schedule;
  final List<Principle> principles;
}

class ChurchDay {
  const ChurchDay(this.day, this.meetings);

  factory ChurchDay.fromJson(Map<String, dynamic> json) =>
      ChurchDay(json['day'] as String, [
        for (final each in json['meetings'] as List<dynamic>)
          (name: each['name'] as String, time: each['time'] as String),
      ]);

  final String day;
  final List<({String name, String time})> meetings;
}

class Principle {
  const Principle({
    required this.kind,
    required this.title,
    required this.verse,
    required this.text,
  });

  factory Principle.fromJson(Map<String, dynamic> json) => Principle(
    kind: json['kind'] as String,
    title: json['title'] as String,
    verse: json['verse'] as String,
    text: json['text'] as String,
  );

  final String kind;
  final String title;
  final String verse;
  final String text;
}
