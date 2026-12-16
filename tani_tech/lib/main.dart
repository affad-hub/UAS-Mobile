import 'package:flutter/material.dart';

void main() {
  runApp(const TaniTechApp());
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
  int selectedIndex = 0;

  final List<Map<String, dynamic>> panen = [
    {
      'nama': 'Padi',
      'jumlah': 500,
      'tanggal': '15 Desember 2026',
      'harga': 7000,
    },
    {
      'nama': 'Jagung',
      'jumlah': 200,
      'tanggal': '14 Desember 2026',
      'harga': 5000,
    },
  ];

  int get totalKg => panen.fold(
      0, (total, item) => total + (item['jumlah'] as int));

  int get totalPendapatan => panen.fold(
      0,
      (total, item) =>
          total + (item['jumlah'] as int) * (item['harga'] as int));

  final List<String> menu = [
    'Beranda',
    'Panen',
    'Analisis',
    'Info Tani'
  ];

  void tambahPanen() async {
    final nama = TextEditingController();
    final jumlah = TextEditingController();
    final harga = TextEditingController();

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Data Panen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nama,
              decoration: const InputDecoration(
                labelText: 'Nama tanaman',
              ),
            ),
            TextField(
              controller: jumlah,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah panen (kg)',
              ),
            ),
            TextField(
              controller: harga,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga per kg (Rp)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil == true &&
        nama.text.isNotEmpty &&
        int.tryParse(jumlah.text) != null &&
        int.tryParse(harga.text) != null) {
      setState(() {
        panen.add({
          'nama': nama.text,
          'jumlah': int.parse(jumlah.text),
          'harga': int.parse(harga.text),
          'tanggal': '16 Desember 2026',
        });
      });
    }

    nama.dispose();
    jumlah.dispose();
    harga.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      beranda(),
      halamanPanen(),
      halamanAnalisis(),
      halamanInfo(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TaniTech 🌱',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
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

  Widget beranda() {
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
          'Kelola pertanian Anda dengan lebih mudah '
          'melalui teknologi digital.',
        ),
        const SizedBox(height: 20),
        kartu('Total Hasil Panen', '$totalKg Kg',
            Icons.agriculture, Colors.green),
        kartu('Total Pendapatan',
            'Rp ${totalPendapatan.toString()}',
            Icons.account_balance_wallet, Colors.orange),
        const SizedBox(height: 20),
        const Text(
          'Menu Utama',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: tambahPanen,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Data Panen'),
        ),
        const SizedBox(height: 12),
        const Text(
          'TaniTech - Teknologi untuk Pertanian yang Lebih Baik.',
          style: TextStyle(color: Colors.green),
        ),
      ],
    );
  }

  Widget halamanPanen() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Data Hasil Panen',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        ...panen.map((item) => Card(
          child: ListTile(
            leading: const Icon(
              Icons.agriculture,
              color: Colors.green,
              size: 35,
            ),
            title: Text(item['nama']),
            subtitle: Text(
              '${item['tanggal']}\n'
              '${item['jumlah']} Kg',
            ),
            isThreeLine: true,
            trailing: Text(
              'Rp ${item['harga']}/kg',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        )),
        const SizedBox(height: 15),
        ElevatedButton.icon(
          onPressed: tambahPanen,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Panen'),
        ),
      ],
    );
  }

  Widget halamanAnalisis() {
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
        const SizedBox(height: 20),
        kartu('Total Produksi', '$totalKg Kg',
            Icons.bar_chart, Colors.green),
        kartu('Total Penjualan',
            'Rp $totalPendapatan',
            Icons.trending_up, Colors.blue),
        const SizedBox(height: 20),
        const Text(
          'Rincian Hasil Panen',
          style: TextStyle(fontSize: 18,
              fontWeight: FontWeight.bold),
        ),
        ...panen.map((item) => ListTile(
          title: Text(item['nama']),
          trailing: Text('${item['jumlah']} Kg'),
        )),
      ],
    );
  }

  Widget halamanInfo() {
    final informasi = [
      ['Tips Merawat Tanaman', 'Lakukan penyiraman secara teratur dan gunakan pupuk sesuai kebutuhan tanaman.'],
      ['Mengatasi Hama', 'Periksa tanaman secara rutin dan lakukan pengendalian hama yang tepat.'],
      ['Penggunaan Pupuk', 'Gunakan pupuk sesuai jenis tanaman dan dosis yang dianjurkan.'],
      ['Informasi Harga Pasar', 'Pantau harga hasil pertanian sebelum menentukan waktu penjualan.'],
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
        ...informasi.map((item) => Card(
          child: ListTile(
            leading: const Icon(
              Icons.eco,
              color: Colors.green,
            ),
            title: Text(item[0]),
            subtitle: Text(item[1]),
          ),
        )),
      ],
    );
  }

  Widget kartu(
    String judul,
    String nilai,
    IconData icon,
    Color warna,
  ) {
    return Card(
      color: warna.withOpacity(0.12),
      child: ListTile(
        leading: Icon(icon, color: warna, size: 35),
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