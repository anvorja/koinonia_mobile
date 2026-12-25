class WelcomeContent {
  const WelcomeContent({
    required this.slug,
    required this.title,
    required this.summary,
    required this.body,
  });

  factory WelcomeContent.fromJson(Map<String, dynamic> json) => WelcomeContent(
    slug: json['slug'] as String,
    title: json['title'] as String,
    summary: json['summary'] as String,
    body: json['body'] as String,
  );

  final String slug;
  final String title;
  final String summary;
  final String body;
}
