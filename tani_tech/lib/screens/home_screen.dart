import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0; // tab yang sedang aktif

  // SEMENTARA: halaman tiruan. Akan kita ganti satu per satu di langkah berikutnya.
  final _pages = const [
    Center(child: Text('Beranda')),
    Center(child: Text('Panen')),
    Center(child: Text('Analisis')),
    Center(child: Text('Info Tani')),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('TaniTech')),
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
            NavigationDestination(icon: Icon(Icons.grass), label: 'Panen'),
            NavigationDestination(
                icon: Icon(Icons.insights), label: 'Analisis'),
            NavigationDestination(
                icon: Icon(Icons.menu_book), label: 'Info Tani'),
          ],
        ),
      );
}