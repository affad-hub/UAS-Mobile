
class Pengeluaran {
  final int? id;
  final String kategori;
  final double jumlah;
  final String tanggal;
  final String catatan;

  Pengeluaran({
    this.id,
    required this.kategori,
    required this.jumlah,
    required this.tanggal,
    required this.catatan,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kategori': kategori,
      'jumlah': jumlah,
      'tanggal': tanggal,
      'catatan': catatan,
    };
  }

  factory Pengeluaran.fromMap(Map<String, dynamic> map) {
    return Pengeluaran(
      id: map['id'] as int?,
      kategori: map['kategori'],
      jumlah: (map['jumlah'] as num).toDouble(),
      tanggal: map['tanggal'],
      catatan: map['catatan'] ?? '',
    );
  }
}
