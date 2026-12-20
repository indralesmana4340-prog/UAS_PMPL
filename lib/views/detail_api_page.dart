import 'package:flutter/material.dart';

import '../models/api_book_model.dart';

// Menampilkan metadata buku API yang dipilih dari katalog referensi.
class DetailApiPage extends StatelessWidget {
  // Halaman menerima buku yang dipilih serta tag Hero dari kartu katalog.
  const DetailApiPage({required this.book, required this.heroTag, super.key});

  final ApiBookModel book;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    // Tampilkan teks pengganti jika API tidak menyediakan penulis.
    final authors = book.authors.isEmpty
        ? 'Penulis tidak diketahui'
        : book.authors.join(', ');
    final description = book.description?.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Buku')),
      // ListView membuat isi detail tetap dapat digulir pada layar kecil.
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 200,
                height: 280,
                child: Hero(
                  // Tag harus sama dengan Hero pada kartu untuk menganimasikan sampul.
                  tag: heroTag,
                  child: book.coverUrl == null
                      ? const _DetailCoverPlaceholder()
                      : Image.network(
                          book.coverUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const _DetailCoverPlaceholder(),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            authors,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          Text('Deskripsi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          // Gunakan pesan pengganti jika deskripsi tidak ada atau hanya berisi spasi.
          Text(
            description == null || description.isEmpty
                ? 'Deskripsi belum tersedia.'
                : description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

// Pengganti visual jika buku tidak memiliki sampul atau gambar gagal dimuat.
class _DetailCoverPlaceholder extends StatelessWidget {
  const _DetailCoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.menu_book, size: 72)),
    );
  }
}
