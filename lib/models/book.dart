class Book {
  final String title;
  final List<String> authors;
  final int firstPublishYear;
  final int coverId;
  final List<String> subjects;
  final String key;
  final int editionCount;

  Book({
    required this.title,
    required this.authors,
    required this.firstPublishYear,
    required this.coverId,
    required this.subjects,
    required this.key,
    required this.editionCount,
  });

  String get coverUrl {
    if (coverId <= 0) return '';
    return 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
  }

  String get openLibraryUrl => 'https://openlibrary.org$key';

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: (json['title'] ?? 'Untitled').toString(),
      authors: _toStringList(json['author_name']),
      firstPublishYear: _toInt(json['first_publish_year']),
      coverId: _toInt(json['cover_i']),
      subjects: _toStringList(json['subject']),
      key: (json['key'] ?? '').toString(),
      editionCount: _toInt(json['edition_count']),
    );
  }

  factory Book.fromCache(Map<String, dynamic> json) {
    return Book(
      title: (json['title'] ?? 'Untitled').toString(),
      authors: _toStringList(json['authors']),
      firstPublishYear: _toInt(json['firstPublishYear']),
      coverId: _toInt(json['coverId']),
      subjects: _toStringList(json['subjects']),
      key: (json['key'] ?? '').toString(),
      editionCount: _toInt(json['editionCount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'authors': authors,
      'firstPublishYear': firstPublishYear,
      'coverId': coverId,
      'subjects': subjects,
      'key': key,
      'editionCount': editionCount,
    };
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String && value.isNotEmpty) {
      return [value];
    }
    return [];
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    return int.tryParse(value.toString()) ?? 0;
  }
}