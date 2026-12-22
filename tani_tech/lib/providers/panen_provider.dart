import 'package:flutter/foundation.dart';
import '../models/panen.dart';
import '../services/db_service.dart';

class PanenProvider extends ChangeNotifier {
  final DbService _db = DbService.instance;

  List<Panen> _items = [];
  bool loading = false;
  String? error;
  String query = '';
  String filterStatus = 'Semua';

  List<Panen> get items => _items;

  // Data setelah dicari dan difilter
  String sortBy = 'Terbaru';

List<Panen> get filtered {
  final data = _items.where((p) {
    final cocokStatus =
        filterStatus == 'Semua' || p.status == filterStatus;

    final cocokNama =
        p.komoditas.toLowerCase().contains(query.toLowerCase());

    return cocokStatus && cocokNama;
  }).toList();

  switch (sortBy) {
    case 'Terlama':
      data.sort((a, b) => a.tanggal.compareTo(b.tanggal));
      break;

    case 'Nama A-Z':
      data.sort((a, b) =>
          a.komoditas.compareTo(b.komoditas));
      break;

    case 'Harga Tertinggi':
      data.sort((a, b) =>
          b.hargaPerKg.compareTo(a.hargaPerKg));
      break;

    case 'Harga Terendah':
      data.sort((a, b) =>
          a.hargaPerKg.compareTo(b.hargaPerKg));
      break;

    default:
      data.sort((a, b) => b.tanggal.compareTo(a.tanggal));
  }

  return data;
}

void setSort(String value) {
  sortBy = value;
  notifyListeners();
}
  // ---------- Ringkasan untuk Beranda ----------
  double get stokKg => _items
      .where((p) => p.status == 'Tersedia')
      .fold(0, (s, p) => s + p.jumlahKg);

  double get pendapatan => _items
      .where((p) => p.status == 'Terjual')
      .fold(0, (s, p) => s + p.total);

  int get jumlahTerjual => _items.where((p) => p.status == 'Terjual').length;

  // ---------- Untuk halaman Analisis ----------
  Map<String, double> get pendapatanPerKomoditas {
    final m = <String, double>{};
    for (final p in _items.where((p) => p.status == 'Terjual')) {
      m[p.komoditas] = (m[p.komoditas] ?? 0) + p.total;
    }
    return m;
  }

  List<String> get daftarKomoditas =>
      (_items.map((p) => p.komoditas).toSet().toList()..sort());

  // Prediksi harga = rata-rata harga 3 catatan terakhir
  double? prediksiHarga(String komoditas) {
    final data = _items.where((p) => p.komoditas == komoditas).toList()
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));
    if (data.isEmpty) return null;
    final last = data.length > 3 ? data.sublist(data.length - 3) : data;
    return last.fold<double>(0, (s, p) => s + p.hargaPerKg) / last.length;
  }

  double? hargaTerakhir(String komoditas) {
    final data = _items.where((p) => p.komoditas == komoditas).toList()
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));
    return data.isEmpty ? null : data.last.hargaPerKg;
  }

  // ---------- Pencarian dan filter ----------
  void setQuery(String v) {
    query = v;
    notifyListeners();
  }

  void setFilter(String v) {
    filterStatus = v;
    notifyListeners();
  }

  // ---------- Operasi data ----------
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _items = await _db.getAll();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    }
    loading = false;
    notifyListeners();
  }

  // Jalankan aksi, lalu muat ulang data. Return true kalau sukses.
  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      await load();
      return true;
    } catch (e) {
      error = 'Gagal menyimpan: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> tambah(Panen p) => _run(() => _db.insert(p));
  Future<bool> ubah(Panen p) => _run(() => _db.update(p));
  Future<bool> hapus(int id) => _run(() => _db.delete(id));
}