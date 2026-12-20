import 'package:flutter/material.dart';

import '../models/book_model.dart';

// Menampilkan informasi lengkap buku pribadi yang dipilih dari halaman utama.
class BookDetailPage extends StatelessWidget {
  const BookDetailPage({required this.book, required this.heroTag, super.key});

  final BookModel book;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = book.status == 'Tersedia'
        ? Icons.menu_book
        : Icons.bookmark_added;
    final borrowedAt = book.borrowedAt;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Buku')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Hero(
              // Hero tag yang sama pada kartu membuat ikon bergerak dan membesar.
              tag: heroTag,
              child: Container(
                key: ValueKey('book-detail-icon-container-${book.id}'),
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 96),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          _BookDetailRow(label: 'Penulis', value: book.author),
          _BookDetailRow(label: 'Status', value: book.status),
          // Informasi peminjaman hanya ditampilkan jika buku sedang dipinjam.
          if (book.borrower.isNotEmpty)
            _BookDetailRow(label: 'Peminjam', value: book.borrower),
          if (borrowedAt != null)
            _BookDetailRow(
              label: 'Tanggal pinjam',
              value: '${borrowedAt.day}/${borrowedAt.month}/${borrowedAt.year}',
            ),
        ],
      ),
    );
  }
}

// Baris label/nilai yang dipakai ulang untuk merapikan informasi detail buku.
class _BookDetailRow extends StatelessWidget {
  const _BookDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
