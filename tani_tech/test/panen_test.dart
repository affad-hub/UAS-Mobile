import 'package:flutter_test/flutter_test.dart';
import 'package:tani_tech/models/panen.dart';
import 'package:tani_tech/widgets/helpers.dart';

void main() {
  test('Menghitung total harga panen dengan benar', () {
    final panen = Panen(
      komoditas: 'Padi',
      jumlahKg: 100,
      hargaPerKg: 6000,
      tanggal: '2026-12-21',
      status: 'Terjual',
      catatan: 'Kualitas baik',
    );
    expect(panen.total, 600000);
  });

  test('Konversi toMap dan fromMap Panen konsisten', () {
    final panen = Panen(
      id: 1,
      komoditas: 'Cabai',
      jumlahKg: 25,
      hargaPerKg: 40000,
      tanggal: '2026-12-21',
      status: 'Tersedia',
      catatan: '',
    );
    final hasil = Panen.fromMap(panen.toMap());
    expect(hasil.komoditas, 'Cabai');
    expect(hasil.jumlahKg, 25);
    expect(hasil.status, 'Tersedia');
  });

  test('Format rupiah dan tanggal helpers', () {
    expect(rp(1250000), 'Rp1.250.000');
    expect(tgl('2026-12-14'), '14 Des 2026');
  });
}