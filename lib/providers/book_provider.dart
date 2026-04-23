import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../services/book_service.dart';

class BookProvider extends ChangeNotifier {
  final BookService _service = BookService();

  List<Book> _books = [];
  List<Book> _filteredBooks = [];
  String _selectedCategory = BookService.categories.first;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isOffline = false;
  String _message = '';

  List<Book> get books => _books;
  List<Book> get filteredBooks => _filteredBooks;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String get message => _message;

  Future<void> initialize() async {
    await loadBooks();
  }

  Future<void> loadBooks({String? category, bool showLoading = true}) async {
    final targetCategory = category ?? _selectedCategory;
    _selectedCategory = targetCategory;

    if (showLoading) {
      _isLoading = true;
      _message = '';
      notifyListeners();
    }

    try {
      final data = await _service.fetchBooksByCategory(targetCategory);
      _books = data;
      _filteredBooks = _applySearch(_books);
      await _service.saveCache(targetCategory, data);
      _isOffline = false;
      _message = 'Data buku kategori $targetCategory berhasil dimuat.';
    } catch (e) {
      _isOffline = true;
      final cached = await _service.loadCache(targetCategory);

      if (cached.isNotEmpty) {
        _books = cached;
        _filteredBooks = _applySearch(_books);
        _message = 'Mode offline. Menampilkan cache terakhir.';
      } else {
        _books = [];
        _filteredBooks = [];
        _message = 'Gagal memuat data buku. Coba lagi nanti.';
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> changeCategory(String category) async {
    if (_selectedCategory == category) return;
    _searchQuery = '';
    await loadBooks(category: category);
  }

  Future<void> searchBooks(String query) async {
    _searchQuery = query;
    await Future.delayed(const Duration(milliseconds: 150));
    _filteredBooks = _applySearch(_books);
    notifyListeners();
  }

  List<Book> _applySearch(List<Book> source) {
    final q = _searchQuery.trim().toLowerCase();

    if (q.isEmpty) return source;

    return source.where((book) {
      final inTitle = book.title.toLowerCase().contains(q);
      final inAuthor = book.authors.any((a) => a.toLowerCase().contains(q));
      final inSubject = book.subjects.any((s) => s.toLowerCase().contains(q));
      final inYear = book.firstPublishYear.toString().contains(q);

      return inTitle || inAuthor || inSubject || inYear;
    }).toList();
  }
}