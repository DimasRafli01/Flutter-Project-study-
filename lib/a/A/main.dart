import 'package:flutter/material.dart';
 
void main() => runApp(const MyApp());
 
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktik UI Minggu 6',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const ProfilPage(),
    );
  }
}
 
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Mahasiswa')),
      body: Column(
        children: const [
          _HeaderProfil(),            // Tahap 2
          SizedBox(height: 48),       // ruang untuk avatar yang menjorok keluar
          _KartuInfo(),               // Tahap 1
          Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Menu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(child: _MenuGrid()), // Tahap 3
        ],
      ),
    );
  }
}
 
// ---------- Tahap 1: Kartu info (Padding, Card, Row, Expanded, Column) ----------
class _KartuInfo extends StatelessWidget {
  const _KartuInfo();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nama Mahasiswa',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('NIM 2023000000'),
                    Text('Prodi TRPL, Politeknik Negeri Medan'),
                  ],
                ),
              ),
              Icon(Icons.verified, color: Colors.green),
            ],
          ),
        ),
      ),
    );
  }
}
 
// ---------- Tahap 2: Header (Stack, Positioned) ----------
class _HeaderProfil extends StatelessWidget {
  const _HeaderProfil();
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none, // agar avatar yang keluar dari batas tetap terlihat
      alignment: Alignment.center,
      children: [
        Container(
          height: 150,
          width: double.infinity,
          color: Theme.of(context).colorScheme.primaryContainer,
        ),
        const Positioned(
          bottom: -40,
          child: CircleAvatar(
            radius: 44,
            backgroundColor: Colors.white,
            child: CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
          ),
        ),
        const Positioned(
          top: 12,
          right: 12,
          child: Chip(label: Text('Semester V')),
        ),
      ],
    );
  }
}
 
// ---------- Tahap 3: Menu (GridView.count) ----------
class _ItemMenu {
  final IconData ikon;
  final String judul;
  const _ItemMenu(this.ikon, this.judul);
}
 
class _MenuGrid extends StatelessWidget {
  const _MenuGrid();
  static const _daftar = [
    _ItemMenu(Icons.schedule, 'Jadwal'),
    _ItemMenu(Icons.grade, 'Nilai'),
    _ItemMenu(Icons.fact_check, 'Presensi'),
    _ItemMenu(Icons.assignment, 'Tugas'),
    _ItemMenu(Icons.menu_book, 'Materi'),
    _ItemMenu(Icons.person, 'Profil'),
  ];
 
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        for (final item in _daftar) _KartuMenu(item: item),
      ],
    );
  }
}
 
class _KartuMenu extends StatelessWidget {
  final _ItemMenu item;
  const _KartuMenu({required this.item});
 
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () {},
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.ikon, size: 32),
            const SizedBox(height: 8),
            Text(item.judul),
          ],
        ),
      ),
    );
  }
}
