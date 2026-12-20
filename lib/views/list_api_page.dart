import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/api_book_model.dart';
import '../providers/api_book_provider.dart';
import 'detail_api_page.dart';

// Menampilkan katalog Open Library: status request, daftar buku, dan refresh.
class ListApiPage extends StatefulWidget {
  const ListApiPage({super.key});

  @override
  State<ListApiPage> createState() => _ListApiPageState();
}

class _ListApiPageState extends State<ListApiPage> {
  @override
  void initState() {
    super.initState();
    // Ambil katalog setelah halaman selesai dibuat agar Provider dapat diakses.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ApiBookProvider>().fetchApiBooks();
    });
  }

  // Buka detail sambil meneruskan data buku dan tag untuk memasangkan animasi Hero.
  Future<void> _openDetails(ApiBookModel book, String heroTag) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailApiPage(book: book, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Referensi')),
      // Consumer membangun ulang tampilan ketika state Provider berubah.
      body: Consumer<ApiBookProvider>(
        builder: (context, provider, _) {
          switch (provider.state) {
            case ViewState.loading:
              // Indikator bahwa permintaan data API sedang berlangsung.
              return const Center(child: CircularProgressIndicator());
            case ViewState.error:
              // Tampilkan error dan sediakan cara untuk mengulangi permintaan API.
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat katalog'
                        '${provider.error == null ? '.' : ': ${provider.error}'}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: provider.fetchApiBooks,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              );
            case ViewState.empty:
              // Berbeda dari error: permintaan berhasil, tetapi hasilnya tidak berisi buku.
              return const Center(
                child: Text('Belum ada buku untuk ditampilkan.'),
              );
            case ViewState.loaded:
              if (provider.books.isEmpty) {
                return const Center(
                  child: Text('Belum ada buku untuk ditampilkan.'),
                );
              }
              // Tarik ke bawah untuk mengambil ulang data katalog dari API.
              return RefreshIndicator(
                onRefresh: provider.fetchApiBooks,
                // GridView.builder membuat kartu sesuai jumlah data yang diterima.
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisExtent: 300,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: provider.books.length,
                  itemBuilder: (context, index) {
                    final book = provider.books[index];
                    // Tag unik ini dipakai Hero pada kartu dan halaman detail.
                    final heroTag =
                        'api-book-cover-${book.workKey ?? 'unknown'}-$index';
                    return _ApiBookCard(
                      book: book,
                      heroTag: heroTag,
                      onTap: () => _openDetails(book, heroTag),
                    );
                  },
                ),
              );
          }
        },
      ),
    );
  }
}

class _ApiBookCard extends StatelessWidget {
  // Menerima data buku, tag animasi, dan aksi yang dijalankan ketika kartu ditekan.
  const _ApiBookCard({
    required this.book,
    required this.heroTag,
    required this.onTap,
  });

  final ApiBookModel book;
  final String heroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Gabungkan nama penulis atau tampilkan teks pengganti jika daftar kosong.
    final authors = book.authors.isEmpty
        ? 'Penulis tidak diketahui'
        : book.authors.join(', ');

    return Card(
      clipBehavior: Clip.antiAlias,
      // InkWell memberi efek sentuh dan menjalankan aksi buka detail.
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Hero(
                // Tag yang sama di DetailApiPage menghubungkan transisi sampul.
                tag: heroTag,
                // Gunakan placeholder bila sampul tidak tersedia atau gagal dimuat.
                child: book.coverUrl == null
                    ? const _CoverPlaceholder()
                    : Image.network(
                        book.coverUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _CoverPlaceholder(),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authors,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.menu_book, size: 56)),
    );
  }
}
