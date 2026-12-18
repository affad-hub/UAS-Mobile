import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'models/panen.dart';
import 'providers/panen_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => PanenProvider()..load(),
      child: const TaniTechApp(),
    ),
  );
}
class TaniTechApp extends StatelessWidget {
  const TaniTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaniTech',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int halamanAktif = 0;

  String rupiah(double angka) {
    return 'Rp ${angka.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TaniTech 🌱',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: halamanAktif,
        children: [
          halamanBeranda(),
          halamanPanen(),
          halamanAnalisis(),
          halamanInfo(),
        ],
      ),
      floatingActionButton: halamanAktif == 1
          ? FloatingActionButton(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              onPressed: () => formPanen(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: halamanAktif,
        onDestinationSelected: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.grass),
            label: 'Panen',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics),
            label: 'Analisis',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book),
            label: 'Info Tani',
          ),
        ],
      ),
    );
  }

  // ================= BERANDA =================

  Widget halamanBeranda() {
    return Consumer<PanenProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Selamat Datang di TaniTech!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Teknologi untuk Pertanian yang Lebih Baik.',
            ),
            const SizedBox(height: 20),

            if (provider.loading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            if (provider.error != null)
              Text(
                provider.error!,
                style: const TextStyle(color: Colors.red),
              ),

            kartu(
              'Stok Panen Tersedia',
              '${provider.stokKg} Kg',
              Icons.agriculture,
              Colors.green,
            ),

            kartu(
              'Total Pendapatan',
              rupiah(provider.pendapatan),
              Icons.account_balance_wallet,
              Colors.orange,
            ),

            kartu(
              'Jumlah Panen Terjual',
              '${provider.jumlahTerjual} Data',
              Icons.shopping_cart,
              Colors.blue,
            ),

            const SizedBox(height: 20),

            const Text(
              'Menu Utama',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  halamanAktif = 1;
                });
                formPanen();
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah Data Panen'),
            ),
          ],
        );
      },
    );
  }

  // ================= DATA PANEN =================

  Widget halamanPanen() {
    return Consumer<PanenProvider>(
      builder: (context, provider, child) {
        final data = provider.filtered;

        return Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Data Hasil Panen',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                onChanged: provider.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Cari nama tanaman...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: DropdownButtonFormField<String>(
                initialValue: provider.filterStatus,
                decoration: const InputDecoration(
                  labelText: 'Filter Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Semua',
                    child: Text('Semua'),
                  ),
                  DropdownMenuItem(
                    value: 'Tersedia',
                    child: Text('Tersedia'),
                  ),
                  DropdownMenuItem(
                    value: 'Terjual',
                    child: Text('Terjual'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    provider.setFilter(value);
                  }
                },
              ),
            ),

            if (provider.loading)
              const CircularProgressIndicator(),

            if (provider.error != null)
              Text(
                provider.error!,
                style: const TextStyle(color: Colors.red),
              ),

            Expanded(
              child: data.isEmpty
                  ? const Center(
                      child: Text('Belum ada data panen.'),
                    )
                  : ListView.builder(
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final item = data[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.green,
                              child: Icon(
                                Icons.grass,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              item.komoditas,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Jumlah: ${item.jumlahKg} Kg\n'
                              'Harga: ${rupiah(item.hargaPerKg)} / Kg\n'
                              'Tanggal: ${item.tanggal}\n'
                              'Total: ${rupiah(item.total)}\n'
                              'Status: ${item.status}\n'
                              'Catatan: ${item.catatan}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  formPanen(item: item);
                                } else if (value == 'hapus') {
                                  hapusPanen(item);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit Data'),
                                ),
                                PopupMenuItem(
                                  value: 'hapus',
                                  child: Text('Hapus Data'),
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
    );
  }

  // ================= FORM TAMBAH DAN EDIT =================

  Future<void> formPanen({Panen? item}) async {
    final formKey = GlobalKey<FormState>();

    final nama = TextEditingController(
      text: item?.komoditas ?? '',
    );

    final jumlah = TextEditingController(
      text: item?.jumlahKg.toString() ?? '',
    );

    final harga = TextEditingController(
      text: item?.hargaPerKg.toString() ?? '',
    );

    final catatan = TextEditingController(
      text: item?.catatan ?? '',
    );

    String status = item?.status ?? 'Tersedia';

    DateTime tanggal = item == null
        ? DateTime.now()
        : DateTime.parse(item.tanggal);

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                item == null
                    ? 'Tambah Data Panen'
                    : 'Edit Data Panen',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nama,
                        decoration: const InputDecoration(
                          labelText: 'Nama Komoditas',
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Nama tanaman wajib diisi';
                          }
                          return null;
                        },
                      ),

                      TextFormField(
                        controller: jumlah,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Jumlah Panen (Kg)',
                        ),
                        validator: (value) {
                          final angka =
                              double.tryParse(value ?? '');
                          if (angka == null || angka <= 0) {
                            return 'Jumlah tidak valid';
                          }
                          return null;
                        },
                      ),

                      TextFormField(
                        controller: harga,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Harga Per Kg (Rp)',
                        ),
                        validator: (value) {
                          final angka =
                              double.tryParse(value ?? '');
                          if (angka == null || angka <= 0) {
                            return 'Harga tidak valid';
                          }
                          return null;
                        },
                      ),

                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(
                          labelText: 'Status Panen',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Tersedia',
                            child: Text('Tersedia'),
                          ),
                          DropdownMenuItem(
                            value: 'Terjual',
                            child: Text('Terjual'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              status = value;
                            });
                          }
                        },
                      ),

                      TextFormField(
                        controller: catatan,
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
                            setDialogState(() {
                              tanggal = pilih;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          '${tanggal.year}-'
                          '${tanggal.month.toString().padLeft(2, '0')}-'
                          '${tanggal.day.toString().padLeft(2, '0')}',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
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

    if (hasil == true && mounted) {
      final data = Panen(
        id: item?.id,
        komoditas: nama.text.trim(),
        jumlahKg: double.parse(jumlah.text),
        hargaPerKg: double.parse(harga.text),
        tanggal:
            '${tanggal.year}-'
            '${tanggal.month.toString().padLeft(2, '0')}-'
            '${tanggal.day.toString().padLeft(2, '0')}',
        status: status,
        catatan: catatan.text.trim(),
      );

      final provider = context.read<PanenProvider>();

      final sukses = item == null
          ? await provider.tambah(data)
          : await provider.ubah(data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sukses
                  ? 'Data berhasil disimpan'
                  : 'Gagal menyimpan data',
            ),
          ),
        );
      }
    }

    nama.dispose();
    jumlah.dispose();
    harga.dispose();
    catatan.dispose();
  }

  // ================= HAPUS DATA =================

  Future<void> hapusPanen(Panen item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: Text(
            'Yakin ingin menghapus ${item.komoditas}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi == true &&
        item.id != null &&
        mounted) {
      final sukses = await context
          .read<PanenProvider>()
          .hapus(item.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sukses
                  ? 'Data berhasil dihapus'
                  : 'Gagal menghapus data',
            ),
          ),
        );
      }
    }
  }

  // ================= ANALISIS =================

  Widget halamanAnalisis() {
    return Consumer<PanenProvider>(
      builder: (context, provider, child) {
        final analisis = provider.pendapatanPerKomoditas;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Analisis Pertanian',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            kartu(
              'Total Stok',
              '${provider.stokKg} Kg',
              Icons.inventory,
              Colors.green,
            ),

            kartu(
              'Total Pendapatan',
              rupiah(provider.pendapatan),
              Icons.trending_up,
              Colors.blue,
            ),

            const SizedBox(height: 20),

            const Text(
              'Pendapatan Per Komoditas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (analisis.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Belum ada data penjualan.'),
              ),

            ...analisis.entries.map(
              (entry) => Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.agriculture,
                    color: Colors.green,
                  ),
                  title: Text(entry.key),
                  trailing: Text(
                    rupiah(entry.value),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Rata-rata Harga Historis',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            ...provider.daftarKomoditas.map((komoditas) {
              final prediksi =
                  provider.prediksiHarga(komoditas);

              return ListTile(
                title: Text(komoditas),
                subtitle: Text(
                  'Rata-rata harga: '
                  '${rupiah(prediksi ?? 0)} / Kg',
                ),
              );
            }),
          ],
        );
      },
    );
  }

  // ================= INFORMASI PERTANIAN =================

  Widget halamanInfo() {
    final informasi = [
      [
        'Tips Merawat Tanaman',
        'Lakukan penyiraman secara teratur dan gunakan pupuk sesuai kebutuhan tanaman.'
      ],
      [
        'Mengatasi Hama',
        'Periksa tanaman secara rutin dan lakukan pengendalian hama yang tepat.'
      ],
      [
        'Penggunaan Pupuk',
        'Gunakan pupuk sesuai jenis tanaman dan dosis yang dianjurkan.'
      ],
      [
        'Informasi Harga Pasar',
        'Pantau harga hasil pertanian sebelum menentukan waktu penjualan.'
      ],
      [
        'Pengelolaan Hasil Panen',
        'Simpan hasil panen di tempat yang bersih dan sesuai jenis komoditas.'
      ],
      [
        'Pencatatan Keuangan',
        'Catat setiap transaksi agar pendapatan dan pengeluaran dapat dipantau.'
      ],
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Informasi Pertanian',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        ...informasi.map(
          (item) => Card(
            child: ListTile(
              leading: const Icon(
                Icons.eco,
                color: Colors.green,
              ),
              title: Text(
                item[0],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(item[1]),
            ),
          ),
        ),
      ],
    );
  }

  // ================= KARTU DASHBOARD =================

  Widget kartu(
    String judul,
    String nilai,
    IconData icon,
    Color warna,
  ) {
    return Card(
      color: warna.withValues(alpha: 0.12),
      child: ListTile(
        leading: Icon(
          icon,
          color: warna,
          size: 35,
        ),
        title: Text(judul),
        subtitle: Text(
          nilai,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}