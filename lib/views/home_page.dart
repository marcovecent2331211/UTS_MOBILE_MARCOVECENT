import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/book_provider.dart';
import '../services/book_service.dart';
import '../widgets/book_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/shimmer_loading.dart';
import 'book_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<void> _bootstrap;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bootstrap = context.read<BookProvider>().initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LabBooks'),
      ),
      body: FutureBuilder(
        future: _bootstrap,
        builder: (context, snapshot) {
          return Consumer<BookProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading && provider.books.isEmpty) {
                return const ShimmerLoading();
              }

              return RefreshIndicator(
                onRefresh: () => provider.loadBooks(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildTopInfo(context, provider),
                    const SizedBox(height: 16),
                    _buildCategoryDropdown(context, provider),
                    const SizedBox(height: 16),
                    _buildSearchField(context, provider),
                    const SizedBox(height: 16),
                    if (provider.message.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          provider.message,
                          style: TextStyle(
                            color: provider.isOffline
                                ? Colors.orange
                                : Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (!provider.isLoading &&
                        provider.filteredBooks.isEmpty &&
                        provider.message.contains('Gagal'))
                      ErrorState(
                        title: 'Data gagal dimuat',
                        subtitle: 'Periksa koneksi lalu tekan coba lagi.',
                        onRetry: () => provider.loadBooks(),
                      )
                    else if (!provider.isLoading && provider.filteredBooks.isEmpty)
                      const EmptyState(
                        title: 'Buku tidak ditemukan',
                        subtitle: 'Coba kata kunci lain atau ganti kategori.',
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.filteredBooks.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                        itemBuilder: (context, index) {
                          final book = provider.filteredBooks[index];
                          return BookCard(
                            book: book,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookDetailPage(book: book),
                                ),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTopInfo(BuildContext context, BookProvider provider) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.menu_book, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.isOffline ? 'Mode Offline' : 'Mode Online',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    provider.isOffline
                        ? 'Menampilkan data terakhir yang tersimpan'
                        : 'Data buku siap dicari dan difilter',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(BuildContext context, BookProvider provider) {
    return DropdownButtonFormField<String>(
      initialValue: provider.selectedCategory,
      decoration: const InputDecoration(
        labelText: 'Pilih kategori buku',
      ),
      items: BookService.categories
          .map(
            (category) => DropdownMenuItem(
              value: category,
              child: Text(category),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          _searchController.clear();
          context.read<BookProvider>().changeCategory(value);
        }
      },
    );
  }

  Widget _buildSearchField(BuildContext context, BookProvider provider) {
    return TextField(
      controller: _searchController,
      decoration: const InputDecoration(
        labelText: 'Cari buku',
        hintText: 'Judul, penulis, subjek, tahun...',
        prefixIcon: Icon(Icons.search),
      ),
      onChanged: (value) {
        context.read<BookProvider>().searchBooks(value);
      },
    );
  }
}