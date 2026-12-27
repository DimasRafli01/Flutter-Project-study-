import 'package:flutter/material.dart';

void main() => runApp(const AplikasiNavigasi());

class AplikasiNavigasi extends StatelessWidget {
  const AplikasiNavigasi({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HalamanMasuk(),
    );
  }
}

// Tombol yang dipakai di semua halaman
Widget tombol(String teks, VoidCallback aksi) {
  return Padding(
    padding: const EdgeInsets.only(top: 8),
    child: ElevatedButton(onPressed: aksi, child: Text(teks)),
  );
}

// Kerangka halaman: judul, warna, dan keterangan 'bisa kembali'
class KerangkaHalaman extends StatelessWidget {
  final String judul;
  final Color warna;
  final List<Widget> isi;
  const KerangkaHalaman({
    super.key,
    required this.judul,
    required this.warna,
    required this.isi,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul), backgroundColor: warna),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Bisa kembali: ${Navigator.canPop(context) ? 'ya' : 'tidak'}'),
            const SizedBox(height: 16),
            ...isi,
          ],
        ),
      ),
    );
  }
}

// 1. Halaman Masuk
class HalamanMasuk extends StatelessWidget {
  const HalamanMasuk({super.key});
  @override
  Widget build(BuildContext context) {
    return KerangkaHalaman(
      judul: 'Masuk',
      warna: Colors.grey.shade400,
      isi: [
        tombol('Masuk', () {
          // pushReplacement: halaman Masuk DIGANTI Beranda,
          // sehingga pengguna tidak bisa kembali ke halaman Masuk.
          Navigator.pushReplacement(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const HalamanBeranda(),
            ),
          );
        }),
      ],
    );
  }
}

// 2. Halaman Beranda (StatefulWidget agar siklus hidupnya bisa diamati)
class HalamanBeranda extends StatefulWidget {
  const HalamanBeranda({super.key});
  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends State<HalamanBeranda> {
  @override
  void initState() {
    super.initState();
    debugPrint('Beranda: initState');
  }

  @override
  void dispose() {
    debugPrint('Beranda: dispose');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KerangkaHalaman(
      judul: 'Beranda',
      warna: Colors.blue.shade200,
      isi: [
        tombol('Buka Profil', () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const HalamanProfil(),
            ),
          );
        }),
      ],
    );
  }
}

// 3. Halaman Profil
class HalamanProfil extends StatelessWidget {
  const HalamanProfil({super.key});
  @override
  Widget build(BuildContext context) {
    return KerangkaHalaman(
      judul: 'Profil',
      warna: Colors.green.shade200,
      isi: [
        tombol('Buka Pengaturan', () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const HalamanPengaturan(),
            ),
          );
        }),
        tombol('Kembali', () {
          Navigator.pop(context); // keluarkan Profil dari tumpukan
        }),
      ],
    );
  }
}

// 4. Halaman Pengaturan
class HalamanPengaturan extends StatelessWidget {
  const HalamanPengaturan({super.key});
  @override
  Widget build(BuildContext context) {
    return KerangkaHalaman(
      judul: 'Pengaturan',
      warna: Colors.orange.shade200,
      isi: [
        tombol('Kembali', () {
          Navigator.pop(context);
        }),
        tombol('Kembali ke Beranda', () {
          // Keluarkan semua halaman sampai tersisa halaman pertama.
          Navigator.popUntil(context, (route) => route.isFirst);
        }),
        tombol('Keluar', () {
          // Ganti seluruh tumpukan dengan satu halaman Masuk.
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute<void>(builder: (context) => const HalamanMasuk()),
            (route) => false,
          );
        }),
      ],
    );
  }
}
