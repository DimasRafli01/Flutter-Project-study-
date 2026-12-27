import 'package:flutter/material.dart';

void main() => runApp(const AplikasiKatalog());

// Data buku (tidak berubah, jadi memakai const)
class Buku {
  final String judul;
  final String penulis;
  final int tahun;
  const Buku(this.judul, this.penulis, this.tahun);
}

const List<Buku> daftarBuku = [
  Buku('Belajar Flutter Dasar', 'Tim Praktikum TRPL', 2024),
  Buku('Dasar Pemrograman Dart', 'Tim Praktikum TRPL', 2023),
  Buku('Layouting dengan Flutter', 'Tim Praktikum TRPL', 2025),
  Buku('Navigasi dan State', 'Tim Praktikum TRPL', 2025),
];

class AplikasiKatalog extends StatelessWidget {
  const AplikasiKatalog({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Jika memakai initialRoute, JANGAN menulis properti home.
      initialRoute: HalamanDaftar.namaRute,
      routes: {
        HalamanDaftar.namaRute: (context) => const HalamanDaftar(),
        HalamanDetail.namaRute: (context) => const HalamanDetail(),
        HalamanKonfirmasi.namaRute: (context) => const HalamanKonfirmasi(),
      },
    );
  }
}

// ---------- Halaman 1: Daftar buku ('/') ----------
class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});
  static const namaRute = '/';
  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  String _status = 'Belum ada aktivitas';
  Future<void> _bukaDetail(Buku buku) async {
    // Kirim data lewat arguments, lalu TUNGGU hasil dari halaman detail.
    final hasil = await Navigator.pushNamed<String>(
      context,
      HalamanDetail.namaRute,
      arguments: buku,
    );
    // Setelah await, pastikan State masih terpasang di widget tree.
    if (!mounted) return;
    // hasil bernilai null jika pengguna menekan tombol kembali biasa.
    if (hasil != null) {
      setState(() => _status = '${buku.judul}: $hasil');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Buku')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Status terakhir: $_status'),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: daftarBuku.length,
              itemBuilder: (context, i) {
                final buku = daftarBuku[i];
                return ListTile(
                  leading: const Icon(Icons.menu_book),
                  title: Text(buku.judul),
                  subtitle: Text(buku.penulis),
                  onTap: () => _bukaDetail(buku),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Halaman 2: Detail buku ('/detail') ----------
class HalamanDetail extends StatelessWidget {
  const HalamanDetail({super.key});
  static const namaRute = '/detail';
  Future<void> _pinjam(BuildContext context, Buku buku) async {
    final hasil = await Navigator.pushNamed<String>(
      context,
      HalamanKonfirmasi.namaRute,
      arguments: buku,
    );
    // Pada StatelessWidget, cek context.mounted setelah await.
    if (!context.mounted) return;
    // Teruskan hasil ke halaman Daftar sambil menutup halaman ini.
    if (hasil != null) Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    // Membaca data kiriman dari arguments, lalu di-cast ke tipe Buku.
    final buku = ModalRoute.of(context)!.settings.arguments as Buku;
    return Scaffold(
      appBar: AppBar(title: Text(buku.judul)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              buku.judul,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Penulis: ${buku.penulis}'),
            Text('Tahun terbit: ${buku.tahun}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _pinjam(context, buku),
              child: const Text('Pinjam Buku'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Halaman 3: Konfirmasi ('/konfirmasi') ----------
class HalamanKonfirmasi extends StatelessWidget {
  const HalamanKonfirmasi({super.key});
  static const namaRute = '/konfirmasi';
  @override
  Widget build(BuildContext context) {
    final buku = ModalRoute.of(context)!.settings.arguments as Buku;
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pinjam "${buku.judul}"?'),
            const SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  // Mengembalikan hasil lewat parameter kedua pop.
                  onPressed: () => Navigator.pop(context, 'Dipinjam'),
                  child: const Text('Ya, pinjam'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context, 'Dibatalkan'),
                  child: const Text('Batal'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
