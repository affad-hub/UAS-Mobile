import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'models/panen.dart';
import 'models/pengeluaran.dart';
import 'providers/panen_provider.dart';
import 'providers/pengeluaran_provider.dart';
import 'services/auth_db.dart';
import 'widgets/helpers.dart';
import 'widgets/state_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PanenProvider()..load()),
        ChangeNotifierProvider(create: (_) => PengeluaranProvider()..load()),
      ],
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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

Future<void> konfirmasiKeluar(BuildContext context) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Keluar'),
      content: const Text('Yakin ingin keluar dari akun ini?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Ya, Keluar'),
        ),
      ],
    ),
  );

  if (ya == true && context.mounted) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }
}

// =======================================================
// 1. DATA AKUN (SQLITE VIA AuthDb)
// =======================================================

class AuthService {
  static Future<String?> login(String username, String password) {
    return AuthDb.login(username, password);
  }

  static Future<String?> register(String username, String password) {
    return AuthDb.register(username, password);
  }
}

// =======================================================
// 1A. HALAMAN LOGIN
// =======================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _prosesLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final role = await AuthService.login(_userCtrl.text, _passCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainPage()),
      );
    } else if (role == 'user') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const KonsumenScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username atau password salah!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.eco, size: 72, color: Colors.green),
                  const SizedBox(height: 12),
                  const Text(
                    'TaniTech',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Masuk ke akun Anda untuk melanjutkan',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _userCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Username wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Password wajib diisi' : null,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _loading ? null : _prosesLogin,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Masuk',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Belum punya akun? '),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RegisterScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Daftar Sekarang',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// 1B. HALAMAN DAFTAR AKUN (KHUSUS KONSUMEN / USER)
// =======================================================

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _konfirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _konfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _prosesDaftar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final error = await AuthService.register(_userCtrl.text, _passCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pendaftaran berhasil! Silakan masuk.'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun Baru'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Buat Akun Konsumen',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Daftar untuk melihat katalog panen dan berbelanja di TaniTech.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _userCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Username wajib diisi';
                    }
                    if (v.trim().length < 4) {
                      return 'Minimal 4 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password wajib diisi';
                    if (v.length < 6) return 'Minimal 6 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _konfirmCtrl,
                  obscureText: _obscure,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi Password',
                    prefixIcon: Icon(Icons.lock_reset),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v != _passCtrl.text) return 'Password tidak cocok';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _loading ? null : _prosesDaftar,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Daftar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// 2. HALAMAN ADMIN (MAIN PAGE)
// =======================================================

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int halamanAktif = 0;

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
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => konfirmasiKeluar(context),
          ),
        ],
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
          setState(() => halamanAktif = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.grass), label: 'Panen'),
          NavigationDestination(icon: Icon(Icons.analytics), label: 'Analisis'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Info Tani'),
        ],
      ),
    );
  }

  // ----------------- BERANDA (TAMPILAN AWAL) -----------------

  Widget halamanBeranda() {
    return Consumer2<PanenProvider, PengeluaranProvider>(
      builder: (context, panenProv, keluarProv, child) {
        if (panenProv.loading) return const LoadingView();
        if (panenProv.error != null) {
          return ErrorView(
            message: panenProv.error!,
            onRetry: panenProv.load,
          );
        }

        final labaBersih = panenProv.pendapatan - keluarProv.totalPengeluaran;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Selamat Datang di TaniTech!',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Teknologi untuk Pertanian yang Lebih Baik.'),
            const SizedBox(height: 20),
            kartu(
              'Stok Panen Tersedia',
              '${panenProv.stokKg} Kg',
              Icons.agriculture,
              Colors.green,
            ),
            kartu(
              'Total Pendapatan',
              rp(panenProv.pendapatan),
              Icons.account_balance_wallet,
              Colors.orange,
            ),
            kartu(
              'Total Pengeluaran',
              rp(keluarProv.totalPengeluaran),
              Icons.money_off,
              Colors.red,
            ),
            kartu(
              'Laba Bersih',
              rp(labaBersih),
              Icons.trending_up,
              Colors.teal,
            ),
            kartu(
              'Jumlah Panen Terjual',
              '${panenProv.jumlahTerjual} Data',
              Icons.shopping_cart,
              Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'Menu Utama',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => halamanAktif = 1);
                formPanen();
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah Data Panen'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PengeluaranScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.receipt_long),
              label: const Text('Kelola Catatan Pengeluaran'),
            ),
          ],
        );
      },
    );
  }

  // ----------------- DATA PANEN -----------------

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
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: provider.filterStatus,
                      decoration: const InputDecoration(
                        labelText: 'Filter Status',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                        DropdownMenuItem(
                            value: 'Tersedia', child: Text('Tersedia')),
                        DropdownMenuItem(
                            value: 'Terjual', child: Text('Terjual')),
                      ],
                      onChanged: (value) {
                        if (value != null) provider.setFilter(value);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: provider.sortBy,
                      decoration: const InputDecoration(
                        labelText: 'Urutkan',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'Terbaru', child: Text('Terbaru')),
                        DropdownMenuItem(
                            value: 'Terlama', child: Text('Terlama')),
                        DropdownMenuItem(
                            value: 'Nama A-Z', child: Text('Nama A-Z')),
                        DropdownMenuItem(
                            value: 'Harga Tertinggi', child: Text('Termahal')),
                        DropdownMenuItem(
                            value: 'Harga Terendah', child: Text('Termurah')),
                      ],
                      onChanged: (value) {
                        if (value != null) provider.setSort(value);
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (provider.loading)
              const Expanded(child: LoadingView())
            else if (provider.error != null)
              Expanded(
                child: ErrorView(
                  message: provider.error!,
                  onRetry: provider.load,
                ),
              )
            else
              Expanded(
                child: data.isEmpty
                    ? const EmptyView(message: 'Belum ada data panen.')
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
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailPanenScreen(
                                      panen: item,
                                      isAdmin: true,
                                    ),
                                  ),
                                );
                              },
                              leading: const CircleAvatar(
                                backgroundColor: Colors.green,
                                child: Icon(Icons.grass, color: Colors.white),
                              ),
                              title: Text(
                                item.komoditas,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Jumlah: ${item.jumlahKg} Kg • ${item.status}\n'
                                'Harga: ${rp(item.hargaPerKg)} / Kg\n'
                                'Tanggal: ${tgl(item.tanggal)}\n'
                                'Total: ${rp(item.total)}',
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
                                      value: 'edit', child: Text('Edit Data')),
                                  PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus Data')),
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

  // ----------------- FORM TAMBAH & EDIT PANEN -----------------

  Future<void> formPanen({Panen? item}) async {
    final formKey = GlobalKey<FormState>();
    final nama = TextEditingController(text: item?.komoditas ?? '');
    final jumlah = TextEditingController(text: item?.jumlahKg.toString() ?? '');
    final harga = TextEditingController(text: item?.hargaPerKg.toString() ?? '');
    final catatan = TextEditingController(text: item?.catatan ?? '');

    String status = item?.status ?? 'Tersedia';
    DateTime tanggal =
        item == null ? DateTime.now() : DateTime.parse(item.tanggal);

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (sbContext, setDialogState) {
            return AlertDialog(
              title:
                  Text(item == null ? 'Tambah Data Panen' : 'Edit Data Panen'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nama,
                        decoration:
                            const InputDecoration(labelText: 'Nama Komoditas'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama tanaman wajib diisi';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: jumlah,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                            labelText: 'Jumlah Panen (Kg)'),
                        validator: (value) {
                          final angka = double.tryParse(value ?? '');
                          if (angka == null || angka <= 0) {
                            return 'Jumlah tidak valid';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: harga,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                            labelText: 'Harga Per Kg (Rp)'),
                        validator: (value) {
                          final angka = double.tryParse(value ?? '');
                          if (angka == null || angka <= 0) {
                            return 'Harga tidak valid';
                          }
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration:
                            const InputDecoration(labelText: 'Status Panen'),
                        items: const [
                          DropdownMenuItem(
                              value: 'Tersedia', child: Text('Tersedia')),
                          DropdownMenuItem(
                              value: 'Terjual', child: Text('Terjual')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => status = value);
                          }
                        },
                      ),
                      TextFormField(
                        controller: catatan,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Catatan'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final pilih = await showDatePicker(
                            context: sbContext,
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

    if (hasil == true && mounted) {
      final data = Panen(
        id: item?.id,
        komoditas: nama.text.trim(),
        jumlahKg: double.parse(jumlah.text),
        hargaPerKg: double.parse(harga.text),
        tanggal: isoDate(tanggal),
        status: status,
        catatan: catatan.text.trim(),
      );

      final provider = context.read<PanenProvider>();
      final sukses =
          item == null ? await provider.tambah(data) : await provider.ubah(data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(sukses ? 'Data berhasil disimpan' : 'Gagal menyimpan data'),
          ),
        );
      }
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      nama.dispose();
      jumlah.dispose();
      harga.dispose();
      catatan.dispose();
    });
  }

  // ----------------- HAPUS PANEN -----------------

  Future<void> hapusPanen(Panen item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data'),
        content: Text('Yakin ingin menghapus ${item.komoditas}?'),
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

    if (konfirmasi == true && item.id != null && mounted) {
      final sukses = await context.read<PanenProvider>().hapus(item.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(sukses ? 'Data berhasil dihapus' : 'Gagal menghapus data'),
          ),
        );
      }
    }
  }

  // ----------------- ANALISIS (DENGAN GRAFIK) -----------------

  Widget halamanAnalisis() {
    return Consumer<PanenProvider>(
      builder: (context, provider, child) {
        final analisis = provider.pendapatanPerKomoditas;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Analisis Pertanian',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            kartu('Total Stok', '${provider.stokKg} Kg', Icons.inventory,
                Colors.green),
            kartu('Total Pendapatan', rp(provider.pendapatan),
                Icons.trending_up, Colors.blue),
            const SizedBox(height: 20),
            const Text(
              'Pendapatan Per Komoditas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (analisis.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Belum ada data penjualan.'),
              )
            else
              Builder(
                builder: (context) {
                  final maxVal =
                      analisis.values.reduce((a, b) => a > b ? a : b);
                  final totalSemua =
                      analisis.values.fold<double>(0, (s, v) => s + v);

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: analisis.entries.map((entry) {
                          final rasio =
                              maxVal == 0 ? 0.0 : entry.value / maxVal;
                          final persen = totalSemua == 0
                              ? 0.0
                              : (entry.value / totalSemua) * 100;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      entry.key,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      '${rp(entry.value)} (${persen.toStringAsFixed(1)}%)',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: rasio,
                                    minHeight: 14,
                                    backgroundColor:
                                        Colors.green.withValues(alpha: 0.15),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      Colors.green,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 20),
            const Text(
              'Rata-rata Harga Historis',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ...provider.daftarKomoditas.map((komoditas) {
              final prediksi = provider.prediksiHarga(komoditas);
              return ListTile(
                title: Text(komoditas),
                subtitle: Text('Rata-rata harga: ${rp(prediksi ?? 0)} / Kg'),
              );
            }),
          ],
        );
      },
    );
  }

  // ----------------- INFO TANI (BISA DIPENCET) -----------------

  Widget halamanInfo() {
    final informasi = [
      {
        'judul': 'Tips Merawat Tanaman',
        'ringkas':
            'Lakukan penyiraman secara teratur dan gunakan pupuk sesuai kebutuhan.',
        'detail':
            '• Siram tanaman pada pagi atau sore hari agar penguapan minimal.\n'
                '• Pastikan drainase lahan baik supaya akar tidak membusuk.\n'
                '• Bersihkan gulma di sekitar tanaman secara rutin setiap 1–2 minggu.\n'
                '• Pangkas daun yang kering atau rusak untuk mencegah penyebaran penyakit.',
        'icon': Icons.water_drop,
        'warna': Colors.blue,
      },
      {
        'judul': 'Mengatasi Hama',
        'ringkas':
            'Periksa tanaman secara rutin dan lakukan pengendalian hama yang tepat.',
        'detail':
            '• Amati bagian bawah daun setiap hari untuk mendeteksi ulat, kutu, atau jamur.\n'
                '• Gunakan perangkap kuning (yellow trap) untuk mengurangi hama serangga.\n'
                '• Utamakan pestisida nabati (seperti ekstrak daun mimba) sebelum bahan kimia.\n'
                '• Pisahkan atau musnahkan tanaman yang sudah terinfeksi parah.',
        'icon': Icons.bug_report,
        'warna': Colors.orange,
      },
      {
        'judul': 'Penggunaan Pupuk',
        'ringkas':
            'Gunakan pupuk sesuai jenis tanaman dan dosis yang dianjurkan.',
        'detail':
            '• Gunakan pupuk organik/kompos sebagai pupuk dasar sebelum tanam.\n'
                '• Berikan pupuk NPK sesuai fase pertumbuhan (vegetatif vs generatif).\n'
                '• Hindari pemupukan saat hujan deras agar nutrisi tidak hanyut.\n'
                '• Simpan pupuk di tempat kering dan jauh dari sinar matahari langsung.',
        'icon': Icons.science,
        'warna': Colors.purple,
      },
      {
        'judul': 'Informasi Harga Pasar',
        'ringkas':
            'Pantau harga hasil pertanian sebelum menentukan waktu penjualan.',
        'detail':
            '• Bandingkan harga di minimal 2–3 pasar atau pengepul sebelum menjual.\n'
                '• Catat tren harga jual di menu Panen agar bisa dilihat di tab Analisis.\n'
                '• Pertimbangkan panen bertahap saat harga sedang turun drastis.\n'
                '• Lakukan grading (pilah kualitas) supaya produk grade A terjual lebih mahal.',
        'icon': Icons.trending_up,
        'warna': Colors.teal,
      },
      {
        'judul': 'Pengelolaan Hasil Panen',
        'ringkas':
            'Simpan hasil panen di tempat yang bersih dan sesuai jenis komoditas.',
        'detail':
            '• Keringkan komoditas seperti padi atau jagung hingga kadar air aman.\n'
                '• Simpan sayur segar di wadah berlubang dan sejuk agar tidak cepat layu.\n'
                '• Hindari menumpuk karung langsung di lantai (gunakan alas kayu/palet).\n'
                '• Segera pisahkan hasil panen yang cacat supaya tidak menular ke yang bagus.',
        'icon': Icons.inventory_2,
        'warna': Colors.brown,
      },
      {
        'judul': 'Pencatatan Keuangan',
        'ringkas':
            'Catat setiap transaksi agar pendapatan dan pengeluaran dapat dipantau.',
        'detail':
            '• Catat semua modal bibit, pupuk, pestisida, dan tenaga kerja di menu Pengeluaran.\n'
                '• Input setiap hasil panen dan perbarui status menjadi Terjual saat laku.\n'
                '• Pantau Laba Bersih di halaman Beranda untuk evaluasi tiap musim tanam.\n'
                '• Sisihkan sebagian keuntungan untuk modal tanam periode berikutnya.',
        'icon': Icons.account_balance_wallet,
        'warna': Colors.green,
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Informasi Pertanian',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Ketuk salah satu topik untuk membaca panduan lengkap.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 15),
        ...informasi.map(
          (item) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    (item['warna'] as Color).withValues(alpha: 0.15),
                child: Icon(
                  item['icon'] as IconData,
                  color: item['warna'] as Color,
                ),
              ),
              title: Text(
                item['judul'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(item['ringkas'] as String),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  builder: (context) => Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              color: item['warna'] as Color,
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item['judul'] as String,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Text(
                          item['detail'] as String,
                          style: const TextStyle(fontSize: 15, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Tutup'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // ----------------- KARTU DASHBOARD -----------------

  Widget kartu(String judul, String nilai, IconData icon, Color warna) {
    return Card(
      color: warna.withValues(alpha: 0.12),
      child: ListTile(
        leading: Icon(icon, color: warna, size: 35),
        title: Text(judul),
        subtitle: Text(
          nilai,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// =======================================================
// 3. HALAMAN KONSUMEN (TAB KATALOG, RIWAYAT & BELI SEBAGIAN)
// =======================================================

class KonsumenScreen extends StatefulWidget {
  const KonsumenScreen({super.key});

  @override
  State<KonsumenScreen> createState() => _KonsumenScreenState();
}

class _KonsumenScreenState extends State<KonsumenScreen> {
  String _cari = '';
  int _tab = 0;

  Future<void> _beliPanen(BuildContext parentContext, Panen item) async {
    final formKey = GlobalKey<FormState>();
    final qtyCtrl = TextEditingController(
      text: item.jumlahKg.toStringAsFixed(0),
    );

    final beliKg = await showDialog<double>(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (sbContext, setDialogState) {
            final angka = double.tryParse(qtyCtrl.text) ?? 0;
            final estimasi = angka * item.hargaPerKg;

            return AlertDialog(
              title: Text('Beli ${item.komoditas}'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Stok tersedia: ${item.jumlahKg} Kg'),
                    Text('Harga: ${rp(item.hargaPerKg)} / Kg'),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: qtyCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Beli (Kg)',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setDialogState(() {}),
                      validator: (v) {
                        final val = double.tryParse(v ?? '');
                        if (val == null || val <= 0) {
                          return 'Masukkan jumlah yang valid';
                        }
                        if (val > item.jumlahKg) {
                          return 'Melebihi stok (${item.jumlahKg} Kg)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Total Bayar: ${rp(estimasi > 0 ? estimasi : 0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final jumlah = double.parse(qtyCtrl.text);
                      Navigator.pop(dialogContext, jumlah);
                    }
                  },
                  child: const Text('Beli Sekarang'),
                ),
              ],
            );
          },
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      qtyCtrl.dispose();
    });

    if (beliKg == null || !mounted) return;

    final provider = context.read<PanenProvider>();
    bool sukses = false;

    if (beliKg >= item.jumlahKg) {
      sukses = await provider.ubah(
        Panen(
          id: item.id,
          komoditas: item.komoditas,
          jumlahKg: item.jumlahKg,
          hargaPerKg: item.hargaPerKg,
          tanggal: item.tanggal,
          status: 'Terjual',
          catatan: item.catatan,
        ),
      );
    } else {
      final sisa = item.jumlahKg - beliKg;
      final okUpdate = await provider.ubah(
        Panen(
          id: item.id,
          komoditas: item.komoditas,
          jumlahKg: sisa,
          hargaPerKg: item.hargaPerKg,
          tanggal: item.tanggal,
          status: 'Tersedia',
          catatan: item.catatan,
        ),
      );
      if (okUpdate) {
        sukses = await provider.tambah(
          Panen(
            komoditas: item.komoditas,
            jumlahKg: beliKg,
            hargaPerKg: item.hargaPerKg,
            tanggal: isoDate(DateTime.now()),
            status: 'Terjual',
            catatan: 'Pembelian sebagian dari stok konsumen',
          ),
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sukses
              ? 'Berhasil membeli $beliKg Kg ${item.komoditas}!'
              : 'Gagal memproses pembelian.',
        ),
      ),
    );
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
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => konfirmasiKeluar(context),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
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

          final targetStatus = _tab == 0 ? 'Tersedia' : 'Terjual';
          final listData = provider.items.where((p) {
            final cocokStatus = p.status == targetStatus;
            final cocokNama =
                p.komoditas.toLowerCase().contains(_cari.toLowerCase());
            return cocokStatus && cocokNama;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: (v) => setState(() => _cari = v),
                  decoration: InputDecoration(
                    hintText: _tab == 0
                        ? 'Cari komoditas tersedia...'
                        : 'Cari riwayat pembelian...',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: listData.isEmpty
                    ? EmptyView(
                        message: _tab == 0
                            ? 'Belum ada hasil panen yang tersedia untuk dibeli.'
                            : 'Belum ada riwayat pembelian.',
                        icon: _tab == 0 ? Icons.storefront : Icons.history,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: listData.length,
                        itemBuilder: (context, index) {
                          final item = listData[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DetailPanenScreen(panen: item),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor:
                                    _tab == 0 ? Colors.green : Colors.blue,
                                child: Icon(
                                  _tab == 0
                                      ? Icons.shopping_basket
                                      : Icons.check,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                item.komoditas,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Stok: ${item.jumlahKg} Kg\n'
                                'Harga: ${rp(item.hargaPerKg)} / Kg\n'
                                'Total: ${rp(item.total)}',
                              ),
                              trailing: _tab == 0
                                  ? FilledButton(
                                      onPressed: () =>
                                          _beliPanen(context, item),
                                      child: const Text('Beli'),
                                    )
                                  : Chip(
                                      label: const Text('Terjual'),
                                      backgroundColor:
                                          Colors.blue.withValues(alpha: 0.15),
                                      labelStyle: TextStyle(
                                        color: Colors.blue[800],
                                        fontWeight: FontWeight.bold,
                                      ),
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

// =======================================================
// 4. HALAMAN DETAIL PANEN
// =======================================================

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
                          color:
                              isTerjual ? Colors.blue[800] : Colors.green[800],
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
                    panen.catatan.isEmpty
                        ? 'Tidak ada catatan.'
                        : panen.catatan,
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

                final sukses =
                    await context.read<PanenProvider>().ubah(dataBaru);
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

// =======================================================
// 5. HALAMAN PENGELUARAN (TAMBAH, EDIT, HAPUS)
// =======================================================

class PengeluaranScreen extends StatelessWidget {
  const PengeluaranScreen({super.key});

  Future<void> _formPengeluaran(
    BuildContext context, {
    Pengeluaran? item,
  }) async {
    final formKey = GlobalKey<FormState>();
    String kategori = item?.kategori ?? 'Pupuk';
    final jumlahCtrl = TextEditingController(
      text: item != null ? item.jumlah.toStringAsFixed(0) : '',
    );
    final catatanCtrl = TextEditingController(text: item?.catatan ?? '');
    DateTime tanggal =
        item == null ? DateTime.now() : DateTime.parse(item.tanggal);

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (sbContext, setDialogState) {
            return AlertDialog(
              title: Text(
                item == null ? 'Tambah Pengeluaran' : 'Edit Pengeluaran',
              ),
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
                          DropdownMenuItem(
                              value: 'Pestisida', child: Text('Pestisida')),
                          DropdownMenuItem(
                              value: 'Tenaga Kerja',
                              child: Text('Tenaga Kerja')),
                          DropdownMenuItem(
                              value: 'Lainnya', child: Text('Lainnya')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => kategori = value);
                          }
                        },
                      ),
                      TextFormField(
                        controller: jumlahCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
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
                            context: sbContext,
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
        id: item?.id,
        kategori: kategori,
        jumlah: double.parse(jumlahCtrl.text),
        tanggal: isoDate(tanggal),
        catatan: catatanCtrl.text.trim(),
      );

      final provider = context.read<PengeluaranProvider>();
      final sukses =
          item == null ? await provider.tambah(data) : await provider.ubah(data);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sukses
                  ? 'Pengeluaran berhasil disimpan'
                  : 'Gagal menyimpan data',
            ),
          ),
        );
      }
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      jumlahCtrl.dispose();
      catatanCtrl.dispose();
    });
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
        onPressed: () => _formPengeluaran(context),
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
                  leading:
                      const Icon(Icons.money_off, color: Colors.red, size: 32),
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
                              onTap: () =>
                                  _formPengeluaran(context, item: item),
                              leading: const CircleAvatar(
                                backgroundColor: Colors.redAccent,
                                child: Icon(Icons.receipt, color: Colors.white),
                              ),
                              title: Text(
                                item.kategori,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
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
                                    icon: const Icon(Icons.edit_outlined,
                                        color: Colors.blue),
                                    onPressed: () =>
                                        _formPengeluaran(context, item: item),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: Colors.red),
                                    onPressed: () =>
                                        _hapusPengeluaran(context, item),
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