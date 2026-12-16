class Panen {
  final int? id;
  final String komoditas;
  final double jumlahKg;
  final double hargaPerKg;
  final String tanggal; // format yyyy-MM-dd
  final String status; // Tersedia atau Terjual
  final String catatan;

  const Panen({
    this.id,
    required this.komoditas,
    required this.jumlahKg,
    required this.hargaPerKg,
    required this.tanggal,
    this.status = 'Tersedia',
    this.catatan = '',
  });

  // Nilai total dihitung otomatis
  double get total => jumlahKg * hargaPerKg;

  // Objek -> Map (untuk disimpan ke SQLite)
  Map<String, dynamic> toMap() => {
        'id': id,
        'komoditas': komoditas,
        'jumlah_kg': jumlahKg,
        'harga_per_kg': hargaPerKg,
        'tanggal': tanggal,
        'status': status,
        'catatan': catatan,
      };

  // Map -> Objek (untuk dibaca dari SQLite)
  factory Panen.fromMap(Map<String, dynamic> m) => Panen(
        id: m['id'] as int?,
        komoditas: m['komoditas'] as String,
        jumlahKg: (m['jumlah_kg'] as num).toDouble(),
        hargaPerKg: (m['harga_per_kg'] as num).toDouble(),
        tanggal: m['tanggal'] as String,
        status: m['status'] as String,
        catatan: (m['catatan'] ?? '') as String,
      );

  // Alias supaya sesuai ketentuan UAS (fromJson/toJson)
  Map<String, dynamic> toJson() => toMap();
  factory Panen.fromJson(Map<String, dynamic> j) => Panen.fromMap(j);
}