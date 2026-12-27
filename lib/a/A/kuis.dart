import 'dart:async';

import 'package:flutter/material.dart';

void main() => runApp(const KuisApp());

class KuisApp extends StatelessWidget {
  const KuisApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HalamanKuis(),
    );
  }
}

class Soal {
  final String pertanyaan;
  final List<String> pilihan;
  final int indeksBenar;
  const Soal(this.pertanyaan, this.pilihan, this.indeksBenar);
}

const List<Soal> daftarSoal = [
  Soal('Widget yang menumpuk anak di atas anak lain adalah ...', [
    'Column',
    'Stack',
    'Padding',
  ], 1),
  Soal('Metode yang dipanggil sekali saat State dibuat adalah ...', [
    'build',
    'initState',
    'dispose',
  ], 1),
  Soal('Kata kunci untuk nilai konstan saat kompilasi adalah ...', [
    'final',
    'var',
    'const',
  ], 2),
];

class HalamanKuis extends StatefulWidget {
  const HalamanKuis({super.key});
  @override
  State<HalamanKuis> createState() => _HalamanKuisState();
}

class _HalamanKuisState extends State<HalamanKuis> {
  static const int _detikPerSoal = 15;
  Timer? _timer;
  int _indeks = 0;
  int _skor = 0;
  int _sisaDetik = _detikPerSoal;
  int? _dipilih;
  bool get _selesai => _indeks >= daftarSoal.length;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_selesai || _dipilih != null) return;
      setState(() {
        _sisaDetik--;
        if (_sisaDetik <= 0) _lanjut();
      });
    });
  }

  void _lanjut() {
    _indeks++;
    _dipilih = null;
    _sisaDetik = _detikPerSoal;
  }

  void _jawab(int i) {
    if (_dipilih != null) return;
    setState(() {
      _dipilih = i;
      if (i == daftarSoal[_indeks].indeksBenar) _skor++;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  ButtonStyle? _warnaTombol(Soal soal, int i) {
    if (_dipilih == null) return null;
    if (i == soal.indeksBenar) {
      return ElevatedButton.styleFrom(backgroundColor: Colors.green.shade200);
    }
    if (i == _dipilih) {
      return ElevatedButton.styleFrom(backgroundColor: Colors.red.shade200);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_selesai) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hasil')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Skor: $_skor / ${daftarSoal.length}',
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => setState(() {
                  _indeks = 0;
                  _skor = 0;
                  _dipilih = null;
                  _sisaDetik = _detikPerSoal;
                }),
                child: const Text('Ulangi'),
              ),
            ],
          ),
        ),
      );
    }
    final soal = daftarSoal[_indeks];
    return Scaffold(
      appBar: AppBar(
        title: Text('Soal ${_indeks + 1} dari ${daftarSoal.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Skor: $_skor'),
                Text('Sisa waktu: $_sisaDetik s'),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  soal.pertanyaan,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            for (var i = 0; i < soal.pilihan.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ElevatedButton(
                  onPressed: () => _jawab(i),
                  style: _warnaTombol(soal, i),
                  child: Text(soal.pilihan[i]),
                ),
              ),
            const Spacer(),
            if (_dipilih != null)
              ElevatedButton(
                onPressed: () => setState(_lanjut),
                child: const Text('Lanjut'),
              ),
          ],
        ),
      ),
    );
  }
}
