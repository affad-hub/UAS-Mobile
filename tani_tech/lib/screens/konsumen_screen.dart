import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/panen.dart';
import '../providers/panen_provider.dart';
import '../widgets/helpers.dart';
import '../widgets/state_view.dart';
import 'detail_panen_screen.dart';
import 'pilih_role_screen.dart';

class KonsumenScreen extends StatefulWidget {
  const KonsumenScreen({super.key});

  @override
  State<KonsumenScreen> createState() => _KonsumenScreenState();
}

class _KonsumenScreenState extends State<KonsumenScreen> {
  String _cari = '';

  Future<void> _beliPanen(BuildContext context, Panen item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pembelian'),
        content: Text(
          'Beli ${item.komoditas} (${item.jumlahKg} Kg) dengan total '
          '${rp(item.total)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Beli Sekarang'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && context.mounted) {
      final dataBaru = Panen(
        id: item.id,
        komoditas: item.komoditas,
        jumlahKg: item.jumlahKg,
        hargaPerKg: item.hargaPerKg,
        tanggal: item.tanggal,
        status: 'Terjual',
        catatan: item.catatan,
      );

      final sukses = await context.read<PanenProvider>().ubah(dataBaru);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sukses
                  ? 'Pembelian berhasil! Status diubah menjadi Terjual.'
                  : 'Gagal memproses pembelian.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaniTech - Pasar Konsumen'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Ganti Akun / Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const PilihRoleScreen()),
              );
            },
          ),
        ],
      ),
      body: Consumer<PanenProvider>(
        builder: (context, provider, child) {
          if (provider.loading) return const LoadingView();
          if (provider.error != null) {
            return ErrorView(
              message: provider.error!,
              onRetry: provider.load,
            );
          }

          final tersedia = provider.items.where((p) {
            final isTersedia = p.status == 'Tersedia';
            final cocokNama =
                p.komoditas.toLowerCase().contains(_cari.toLowerCase());
            return isTersedia && cocokNama;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: (v) => setState(() => _cari = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari komoditas tersedia...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: tersedia.isEmpty
                    ? const EmptyView(
                        message: 'Belum ada hasil panen yang tersedia untuk dibeli.',
                        icon: Icons.storefront,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: tersedia.length,
                        itemBuilder: (context, index) {
                          final item = tersedia[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailPanenScreen(panen: item),
                                  ),
                                );
                              },
                              leading: const CircleAvatar(
                                backgroundColor: Colors.green,
                                child: Icon(Icons.shopping_basket, color: Colors.white),
                              ),
                              title: Text(
                                item.komoditas,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Stok: ${item.jumlahKg} Kg\n'
                                'Harga: ${rp(item.hargaPerKg)} / Kg\n'
                                'Total: ${rp(item.total)}',
                              ),
                              trailing: FilledButton(
                                onPressed: () => _beliPanen(context, item),
                                child: const Text('Beli'),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}