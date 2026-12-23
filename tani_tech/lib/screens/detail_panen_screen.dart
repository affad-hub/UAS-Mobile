import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/panen.dart';
import '../providers/panen_provider.dart';
import '../widgets/helpers.dart';

class DetailPanenScreen extends StatelessWidget {
  final Panen panen;
  final bool isAdmin;

  const DetailPanenScreen({
    super.key,
    required this.panen,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    final isTerjual = panen.status == 'Terjual';

    return Scaffold(
      appBar: AppBar(
        title: Text(panen.komoditas),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          panen.komoditas,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(panen.status),
                        backgroundColor: isTerjual
                            ? Colors.blue.withValues(alpha: 0.15)
                            : Colors.green.withValues(alpha: 0.15),
                        labelStyle: TextStyle(
                          color: isTerjual ? Colors.blue[800] : Colors.green[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _barisInfo('Tanggal Panen', tgl(panen.tanggal)),
                  _barisInfo('Jumlah Panen', '${panen.jumlahKg} Kg'),
                  _barisInfo('Harga per Kg', rp(panen.hargaPerKg)),
                  const Divider(height: 24),
                  _barisInfo('Total Nilai', rp(panen.total), tebal: true),
                  const SizedBox(height: 16),
                  const Text(
                    'Catatan:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    panen.catatan.isEmpty ? 'Tidak ada catatan.' : panen.catatan,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (isAdmin)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: isTerjual ? Colors.orange : Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                final statusBaru = isTerjual ? 'Tersedia' : 'Terjual';
                final dataBaru = Panen(
                  id: panen.id,
                  komoditas: panen.komoditas,
                  jumlahKg: panen.jumlahKg,
                  hargaPerKg: panen.hargaPerKg,
                  tanggal: panen.tanggal,
                  status: statusBaru,
                  catatan: panen.catatan,
                );

                final sukses = await context.read<PanenProvider>().ubah(dataBaru);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        sukses
                            ? 'Status diubah menjadi $statusBaru'
                            : 'Gagal mengubah status',
                      ),
                    ),
                  );
                  if (sukses) Navigator.pop(context);
                }
              },
              icon: Icon(isTerjual ? Icons.undo : Icons.check_circle_outline),
              label: Text(
                isTerjual ? 'Kembalikan ke Tersedia' : 'Tandai Sudah Terjual',
              ),
            ),
        ],
      ),
    );
  }

  Widget _barisInfo(String label, String nilai, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(
            nilai,
            style: TextStyle(
              fontSize: tebal ? 18 : 15,
              fontWeight: tebal ? FontWeight.bold : FontWeight.w500,
              color: tebal ? Colors.green[800] : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}