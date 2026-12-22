import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pengeluaran.dart';
import '../providers/pengeluaran_provider.dart';
import '../widgets/helpers.dart';
import '../widgets/state_view.dart';

class PengeluaranScreen extends StatelessWidget {
  const PengeluaranScreen({super.key});

  Future<void> _formTambahPengeluaran(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    String kategori = 'Pupuk';
    final jumlahCtrl = TextEditingController();
    final catatanCtrl = TextEditingController();
    DateTime tanggal = DateTime.now();

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Pengeluaran'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: kategori,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Bibit', child: Text('Bibit')),
                          DropdownMenuItem(value: 'Pupuk', child: Text('Pupuk')),
                          DropdownMenuItem(value: 'Pestisida', child: Text('Pestisida')),
                          DropdownMenuItem(value: 'Tenaga Kerja', child: Text('Tenaga Kerja')),
                          DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => kategori = value);
                          }
                        },
                      ),
                      TextFormField(
                        controller: jumlahCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Jumlah Biaya (Rp)',
                        ),
                        validator: (value) {
                          final angka = double.tryParse(value ?? '');
                          if (angka == null || angka <= 0) {
                            return 'Nominal tidak valid';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: catatanCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Catatan',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final pilih = await showDatePicker(
                            context: context,
                            initialDate: tanggal,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (pilih != null) {
                            setDialogState(() => tanggal = pilih);
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: Text(isoDate(tanggal)),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (hasil == true && context.mounted) {
      final data = Pengeluaran(
        kategori: kategori,
        jumlah: double.parse(jumlahCtrl.text),
        tanggal: isoDate(tanggal),
        catatan: catatanCtrl.text.trim(),
      );

      final sukses = await context.read<PengeluaranProvider>().tambah(data);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sukses ? 'Pengeluaran berhasil disimpan' : 'Gagal menyimpan data',
            ),
          ),
        );
      }
    }

    jumlahCtrl.dispose();
    catatanCtrl.dispose();
  }

  Future<void> _hapusPengeluaran(BuildContext context, Pengeluaran item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pengeluaran'),
        content: Text('Yakin ingin menghapus biaya ${item.kategori}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && item.id != null && context.mounted) {
      final sukses =
          await context.read<PengeluaranProvider>().hapus(item.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sukses ? 'Data berhasil dihapus' : 'Gagal menghapus data',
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
        title: const Text('Catatan Pengeluaran'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        onPressed: () => _formTambahPengeluaran(context),
        child: const Icon(Icons.add),
      ),
      body: Consumer<PengeluaranProvider>(
        builder: (context, provider, child) {
          if (provider.loading) return const LoadingView();
          if (provider.error != null) {
            return ErrorView(
              message: provider.error!,
              onRetry: provider.load,
            );
          }

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(12),
                color: Colors.red.withValues(alpha: 0.1),
                child: ListTile(
                  leading: const Icon(Icons.money_off, color: Colors.red, size: 32),
                  title: const Text('Total Pengeluaran'),
                  subtitle: Text(
                    rp(provider.totalPengeluaran),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: provider.data.isEmpty
                    ? const EmptyView(
                        message: 'Belum ada catatan pengeluaran.',
                        icon: Icons.receipt_long,
                      )
                    : ListView.builder(
                        itemCount: provider.data.length,
                        itemBuilder: (context, index) {
                          final item = provider.data[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.redAccent,
                                child: Icon(Icons.receipt, color: Colors.white),
                              ),
                              title: Text(
                                item.kategori,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${tgl(item.tanggal)}\n'
                                '${item.catatan.isEmpty ? "-" : item.catatan}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    rp(item.jumlah),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => _hapusPengeluaran(context, item),
                                  ),
                                ],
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