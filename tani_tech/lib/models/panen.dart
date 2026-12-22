
class Panen {
  final int? id;
  final String komoditas;
  final double jumlahKg;
  final double hargaPerKg;
  final String tanggal;
  final String status;
  final String catatan;

  Panen({
    this.id,
    required this.komoditas,
    required this.jumlahKg,
    required this.hargaPerKg,
    required this.tanggal,
    required this.status,
    required this.catatan,
  });

  // Menghitung total harga panen
  double get total => jumlahKg * hargaPerKg;

  // Mengubah data menjadi Map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'komoditas': komoditas,
      'jumlah_kg': jumlahKg,
      'harga_per_kg': hargaPerKg,
      'tanggal': tanggal,
      'status': status,
      'catatan': catatan,
    };
  }

  // Mengambil data dari SQLite
  factory Panen.fromMap(Map<String, dynamic> map) {
    return Panen(
      id: map['id'] as int?,
      komoditas: map['komoditas'] as String,
      jumlahKg: (map['jumlah_kg'] as num).toDouble(),
      hargaPerKg: (map['harga_per_kg'] as num).toDouble(),
      tanggal: map['tanggal'] as String,
      status: map['status'] as String,
      catatan: map['catatan'] as String? ?? '',
    );
  }
}
