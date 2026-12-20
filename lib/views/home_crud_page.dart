import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/book_model.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../services/native_channel_service.dart';
import 'book_detail_page.dart';
import 'list_api_page.dart';

// Halaman pengelolaan koleksi pribadi: daftar, filter, tambah, edit, dan hapus buku.
class HomeCrudPage extends StatefulWidget {
  const HomeCrudPage({super.key});

  @override
  State<HomeCrudPage> createState() => _HomeCrudPageState();
}

// Filter lokal untuk menampilkan semua, buku tersedia, atau buku dipinjam.
enum _BookFilter { semua, tersedia, dipinjam }

class _HomeCrudPageState extends State<HomeCrudPage> {
  _BookFilter _selectedFilter = _BookFilter.semua;

  // Bottom sheet yang sama dipakai untuk menambah buku baru maupun mengedit buku.
  Future<void> _showBookForm(BuildContext context, {BookModel? book}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BookFormSheet(book: book),
    );
  }

  // Buka detail dan teruskan Hero tag yang sama agar ikon berpindah dengan animasi.
  Future<void> _openBookDetails(BuildContext context, BookModel book) {
    final heroTag = 'book-icon-${book.id}';
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailPage(book: book, heroTag: heroTag),
      ),
    );
  }

  // Katalog ini memakai API Open Library, terpisah dari koleksi pribadi Firestore.
  Future<void> _openApiCatalog() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ListApiPage()),
    );
  }

  // Minta konfirmasi sebelum menghapus agar data tidak terhapus karena salah tekan.
  Future<void> _confirmDelete(BuildContext context, BookModel book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus buku?'),
        content: Text('Buku "${book.title}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<BookProvider>().deleteBook(book.id);
    } catch (exception) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus buku: $exception')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perpustakaan Mini'),
        actions: [
          // Navigasi menuju katalog referensi dari API publik.
          IconButton(
            tooltip: 'Katalog Referensi',
            onPressed: _openApiCatalog,
            icon: const Icon(Icons.menu_book_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              try {
                // Bersihkan data lokal sebelum mengakhiri sesi pengguna.
                context.read<BookProvider>().clearData();
                await context.read<AuthProvider>().logout();
              } catch (exception) {
                if (!context.mounted) return;
                context.read<BookProvider>().fetchBooksStream();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal logout: $exception')),
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      // Consumer membangun ulang daftar saat data/status dari BookProvider berubah.
      body: Consumer<BookProvider>(
        builder: (context, provider, _) {
          // Pisahkan tampilan loading/error dari daftar yang sudah berhasil dimuat.
          if (provider.state == BookViewState.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.state == BookViewState.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat buku: ${provider.error}'),
              ),
            );
          }
          // Filter hanya mengubah tampilan; data utama tetap berada di Provider.
          final filteredBooks = provider.books.where((book) {
            return switch (_selectedFilter) {
              _BookFilter.semua => true,
              _BookFilter.tersedia => book.status == 'Tersedia',
              _BookFilter.dipinjam => book.status == 'Dipinjam',
            };
          }).toList();

          return Column(
            children: [
              SingleChildScrollView(
                key: const ValueKey('home-filter-scroll'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    _buildFilterChip(_BookFilter.semua, 'Semua'),
                    const SizedBox(width: 8),
                    _buildFilterChip(_BookFilter.tersedia, 'Tersedia'),
                    const SizedBox(width: 8),
                    _buildFilterChip(_BookFilter.dipinjam, 'Dipinjam'),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _checkBatteryLevel,
                      icon: const Icon(Icons.battery_std, size: 18),
                      label: const Text('Cek Baterai'),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 36),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filteredBooks.isEmpty
                    ? Center(
                        child: Text(
                          provider.books.isEmpty &&
                                  _selectedFilter == _BookFilter.semua
                              ? 'Belum ada buku. Tambahkan buku untuk memulai.'
                              : _emptyFilterMessage,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredBooks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final book = filteredBooks[index];
                          return _buildBookCard(context, book);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBookForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Buku'),
      ),
    );
  }

  Widget _buildBookCard(BuildContext context, BookModel book) {
    final heroTag = 'book-icon-${book.id}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                InkWell(
                  key: ValueKey('book-icon-${book.id}'),
                  customBorder: const CircleBorder(),
                  onTap: () => _openBookDetails(context, book),
                  child: Hero(
                    // Tag ini dipasangkan dengan Hero pada halaman detail buku.
                    tag: heroTag,
                    child: AnimatedContainer(
                      key: ValueKey('book-icon-container-${book.id}'),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutBack,
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        book.status == 'Tersedia'
                            ? Icons.menu_book
                            : Icons.bookmark_added,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(book.author),
                      const SizedBox(height: 6),
                      _buildBookStatus(book),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') {
                      _showBookForm(context, book: book);
                    } else if (action == 'delete') {
                      _confirmDelete(context, book);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookStatus(BookModel book) {
    // Warna dan ikon membantu membedakan buku tersedia dan sedang dipinjam.
    final isAvailable = book.status == 'Tersedia';
    final statusColor = isAvailable ? Colors.green : Colors.orange;
    final foregroundColor = isAvailable
        ? Colors.green.shade800
        : Colors.orange.shade900;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isAvailable ? 10 : 8,
          vertical: isAvailable ? 5 : 4,
        ),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.12),
          border: Border.all(color: statusColor),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isAvailable
                  ? Icons.check_circle_outline
                  : Icons.bookmark_added_outlined,
              size: 14,
              color: foregroundColor,
            ),
            const SizedBox(width: 4),
            Text(
              book.status,
              style: TextStyle(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _emptyFilterMessage {
    return switch (_selectedFilter) {
      _BookFilter.semua => 'Belum ada buku. Tambahkan buku untuk memulai.',
      _BookFilter.tersedia => 'Tidak ada buku yang tersedia.',
      _BookFilter.dipinjam => 'Tidak ada buku yang sedang dipinjam.',
    };
  }

  Future<void> _checkBatteryLevel() async {
    try {
      // Nilai baterai dibaca melalui MethodChannel di sisi Android (Kotlin).
      final batteryLevel = await NativeChannelService.getBatteryLevel();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Baterai: $batteryLevel%')));
    } on PlatformException catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memeriksa baterai: '
            '${exception.message ?? exception.code}',
          ),
        ),
      );
    }
  }

  Widget _buildFilterChip(_BookFilter filter, String label) {
    // setState memberi tahu Flutter bahwa filter terpilih telah berubah.
    return ChoiceChip(
      label: Text(label),
      selected: _selectedFilter == filter,
      onSelected: (_) => setState(() => _selectedFilter = filter),
    );
  }
}

// Form tambah/edit buku yang menyimpan data ke Firestore melalui BookProvider.
class _BookFormSheet extends StatefulWidget {
  const _BookFormSheet({this.book});

  final BookModel? book;

  @override
  State<_BookFormSheet> createState() => _BookFormSheetState();
}

class _BookFormSheetState extends State<_BookFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _borrowerController;
  late String _status;
  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Saat mengedit, isi form dengan data buku; saat menambah, gunakan nilai awal.
    final book = widget.book;
    _titleController = TextEditingController(text: book?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _borrowerController = TextEditingController(text: book?.borrower ?? '');
    _status = book?.status ?? 'Tersedia';
  }

  @override
  void dispose() {
    // Controller harus dilepas saat bottom sheet ditutup.
    _titleController.dispose();
    _authorController.dispose();
    _borrowerController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    // Mencegah judul atau penulis kosong/berisi spasi saja.
    if (value == null || value.trim().isEmpty) return 'Bagian ini wajib diisi.';
    return null;
  }

  Future<void> _save() async {
    // Hentikan penyimpanan jika validasi form gagal.
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final book = widget.book;
    // Susun model; data peminjam/tanggal hanya disimpan untuk status Dipinjam.
    final updatedBook = BookModel(
      id: book?.id ?? '',
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      status: _status,
      borrower: _status == 'Dipinjam' ? _borrowerController.text.trim() : '',
      borrowedAt: _status == 'Dipinjam'
          ? book?.borrowedAt ?? DateTime.now()
          : null,
    );

    try {
      final bookProvider = context.read<BookProvider>();
      if (book == null) {
        // ID kosong menandakan operasi tambah; Firestore akan membuat ID dokumen.
        await bookProvider.addBook(updatedBook);
      } else {
        // Jika model awal tersedia, perbarui dokumen Firestore yang sama.
        await bookProvider.updateBook(updatedBook);
      }

      if (mounted && (book == null || book.status != updatedBook.status)) {
        try {
          // Beri umpan balik getar saat buku ditambah atau status pinjam berubah.
          await NativeChannelService.vibrateDevice();
        } catch (exception) {
          debugPrint('Gagal mengakses native vibration channel: $exception');
        }
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan buku: $exception')),
      );
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                book == null ? 'Tambah Buku' : 'Edit Buku',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: 'Penulis',
                  border: OutlineInputBorder(),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Tersedia', child: Text('Tersedia')),
                  DropdownMenuItem(value: 'Dipinjam', child: Text('Dipinjam')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
              if (_status == 'Dipinjam') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _borrowerController,
                  decoration: const InputDecoration(
                    labelText: 'Peminjam',
                    border: OutlineInputBorder(),
                  ),
                  validator: _requiredValidator,
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(book == null ? 'Simpan' : 'Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
