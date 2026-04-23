import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

class BookService {
  static const String baseUrl = 'https://openlibrary.org';

  static const List<String> categories = [
    'fantasy',
    'romance',
    'history',
    'mystery',
    'horror',
    'biography',
    'adventure',
    'poetry',
    'science',
    'children',
  ];

  Future<List<Book>> fetchBooksByCategory(String category) async {
    final uri = Uri.https(
      'openlibrary.org',
      '/search.json',
      {
        'q': 'subject:$category',
        'limit': '20',
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Failed to load books');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected API response');
    }

    final docs = decoded['docs'] as List<dynamic>? ?? [];

    return docs
        .map((item) => Book.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCache(String category, List<Book> books) async {
    final prefs = await SharedPreferences.getInstance();
    final data = books.map((b) => b.toJson()).toList();
    await prefs.setString('books_cache_$category', jsonEncode(data));
  }

  Future<List<Book>> loadCache(String category) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('books_cache_$category');

    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);

    if (decoded is! List) return [];

    return decoded
        .map((item) => Book.fromCache(item as Map<String, dynamic>))
        .toList();
  }
}