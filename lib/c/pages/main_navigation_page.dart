import 'package:flutter/material.dart';
import 'login_page.dart';
import 'transaksi_page.dart';
import 'produk_page.dart';
import 'kategori_page.dart';
import 'pelanggan_page.dart';
import 'kelola_kasir_page.dart';

class MainNavigationPage extends StatefulWidget {
  final Map<String, dynamic> currentUser;

  const MainNavigationPage({super.key, required this.currentUser});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  bool get _isAdmin => widget.currentUser['role'] == 1;

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = _isAdmin
        ? [
            TransaksiPage(currentUser: widget.currentUser),
            const ProdukPage(isAdmin: true),
            const KategoriPage(),
            const PelangganPage(),
            const KelolaKasirPage(),
          ]
        : [
            TransaksiPage(currentUser: widget.currentUser),
            const PelangganPage(),
            const ProdukPage(isAdmin: false),
          ];

    final List<BottomNavigationBarItem> navItems = _isAdmin
        ? const [
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Transaksi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.headphones),
              label: 'Produk',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category),
              label: 'Kategori',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Pelanggan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.manage_accounts),
              label: 'Kasir',
            ),
          ]
        : const [
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Transaksi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Pelanggan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.headphones),
              label: 'Produk',
            ),
          ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text(
              'Aksesoris Ponsel Store',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              '${widget.currentUser['nama_user']} (${_isAdmin ? 'Admin' : 'Kasir'})',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.green,
        items: navItems,
      ),
    );
  }
}