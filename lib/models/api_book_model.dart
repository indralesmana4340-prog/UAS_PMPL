// Bentuk data buku API yang dipakai oleh halaman katalog dan detail.
class ApiBookModel {
  const ApiBookModel({
    required this.title,
    required this.authors,
    this.workKey,
    this.coverUrl,
    this.description,
  });

  // Data yang diambil dari Open Library; sebagian informasi bisa tidak tersedia.
  final String title;
  final List<String> authors;
  final String? workKey;
  final String? coverUrl;
  final String? description;

  // Mengubah satu objek JSON dari API menjadi objek ApiBookModel.
  factory ApiBookModel.fromJson(Map<String, dynamic> json) {
    final authorsJson = json['authors'];
    // Respons authors berupa daftar objek; ambil nama penulis yang valid saja.
    final authors = authorsJson is List
        ? authorsJson
            .whereType<Map<String, dynamic>>()
            .map((author) => author['name'])
            .whereType<String>()
            .toList()
        : <String>[];

    final coverId = json['cover_id'];
    final descriptionJson = json['description'];
    // Deskripsi API bisa berupa teks langsung atau objek yang memiliki field value.
    final description = switch (descriptionJson) {
      String value => value,
      Map<String, dynamic> value when value['value'] is String =>
        value['value'] as String,
      _ => null,
    };

    return ApiBookModel(
      title: json['title'] as String? ?? 'Untitled',
      authors: authors,
      workKey: json['key'] as String?,
      // Open Library menyediakan ID sampul; ID ini dipakai untuk membentuk URL gambar.
      coverUrl: coverId is int
          ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
          : null,
      description: description,
    );
  }
}
