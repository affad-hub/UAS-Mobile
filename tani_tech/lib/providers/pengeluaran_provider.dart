import 'package:flutter/foundation.dart';
import '../models/pengeluaran.dart';
import '../services/db_service.dart';

class PengeluaranProvider extends ChangeNotifier {
  final DbService _db = DbService.instance;

  List<Pengeluaran> _data = [];
  bool loading = false;
  String? error;

  List<Pengeluaran> get data => _data;

  double get totalPengeluaran =>
      _data.fold<double>(0, (total, item) => total + item.jumlah);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _data = await _db.getAllPengeluaran();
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
    } catch (_) {
      return false;
    }
  }

  Future<bool> tambah(Pengeluaran p) => _run(() => _db.insertPengeluaran(p));
  Future<bool> hapus(int id) => _run(() => _db.deletePengeluaran(id));
  Future<bool> ubah(Pengeluaran p) => _run(() => _db.updatePengeluaran(p));
}