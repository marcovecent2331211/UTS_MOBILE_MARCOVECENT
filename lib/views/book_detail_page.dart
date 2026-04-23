import 'package:flutter/material.dart';
import '../models/book.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;

  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final poster = book.coverUrl.isNotEmpty
        ? book.coverUrl
        : 'https://via.placeholder.com/300x450?text=No+Image';

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  poster,
                  height: 360,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 360,
                      width: double.infinity,
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(Icons.broken_image, size: 72),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              book.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (book.firstPublishYear > 0)
                  _chip('Tahun: ${book.firstPublishYear}'),
                if (book.editionCount > 0)
                  _chip('Edition: ${book.editionCount}'),
                if (book.key.isNotEmpty) _chip(book.key),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Penulis',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: book.authors.isEmpty
                  ? [_chip('Tidak tersedia')]
                  : book.authors.map(_chip).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Subjek',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: book.subjects.isEmpty
                  ? [_chip('Tidak tersedia')]
                  : book.subjects.map(_chip).toList(),
            ),
            const SizedBox(height: 16),
            const Text(
              'Open Library Page',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SelectableText(book.openLibraryUrl),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Chip(label: Text(text));
  }
}