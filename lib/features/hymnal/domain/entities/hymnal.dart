class Hymnal {
  const Hymnal({
    required this.folder,
    required this.pages,
    required this.hymns,
  });

  factory Hymnal.fromJson(String folder, Map<String, dynamic> json) => Hymnal(
    folder: folder,
    pages: json['pages'] as int,
    hymns: [
      for (final each in json['hymns'] as List<dynamic>)
        Hymn.fromJson(each as Map<String, dynamic>),
    ],
  );

  /// Where the images are: only who signed in learns it.
  final String folder;
  final int pages;
  final List<Hymn> hymns;

  List<Hymn> search(String text) {
    final wanted = _plain(text);
    if (int.tryParse(wanted) != null) {
      return [
        for (final each in hymns)
          if ('${each.number}'.startsWith(wanted)) each,
      ];
    }
    return [
      for (final each in hymns)
        if (_plain(each.title).contains(wanted)) each,
    ];
  }

  /// What is read on a page: a hymn may also take the next ones, and two short
  /// ones may share it.
  String titleOf(int page) {
    final here = hymns.where((each) => each.page == page);
    final before = hymns.where((each) => each.page < page);
    final read = here.isNotEmpty ? here : [if (before.isNotEmpty) before.last];
    return read.map((each) => '${each.number}. ${each.title}').join(' / ');
  }

  static String _plain(String text) {
    const accents = 'áàéèíìóòúùüñ';
    const letters = 'aaeeiioouuun';
    final plain = text.toLowerCase().split('').map((each) {
      final at = accents.indexOf(each);
      return at < 0 ? each : letters[at];
    }).join();
    return plain.replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();
  }
}

class Hymn {
  const Hymn(this.number, this.title, this.page);

  factory Hymn.fromJson(Map<String, dynamic> json) =>
      Hymn(json['number'] as int, json['title'] as String, json['page'] as int);

  final int number;
  final String title;
  final int page;
}
