import 'dart:async';

import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: HalamanUtama()));

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});
  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class Sesi {
  final String nama;
  final int durasi;

  const Sesi(this.nama, this.durasi);
}

class _HalamanUtamaState extends State<HalamanUtama> {
  bool _tampil = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Pomodoro Dimas 080'),
        backgroundColor: const Color.fromARGB(255, 255, 136, 24),
      ),
      body: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_tampil) const Expanded(child: Pomodoro()),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _tampil = !_tampil),
              child: Text(_tampil ? 'Hapus widget' : 'Tampilkan widget'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class Pomodoro extends StatefulWidget {
  const Pomodoro({super.key});
  @override
  State<Pomodoro> createState() {
    return _PomodoroState();
  }
}

class _PomodoroState extends State<Pomodoro> {
  static const List<Sesi> _daftarSesi = [
    Sesi('Belajar', 25),
    Sesi('Istirahat', 5),
    Sesi('Belajar', 25),
    Sesi('Istirahat Panjang', 15),
  ];

  int? _indeksSesi;
  int _detik = 0;
  Timer? _timer;
  bool timerS = true;

  @override
  void initState() {
    super.initState();
    debugPrint('1. initState (mounted: $mounted)');
  }

  @override
  void dispose() {
    _timer?.cancel();
    debugPrint('2. Dispose (mounted: $mounted)');
    super.dispose();
  }

  void start() {
    if (_indeksSesi == null) {
      _indeksSesi = 0;
      _detik = _daftarSesi[0].durasi;
    }

    setState(() {
      timerS = false;
    });

    if (_timer != null && _timer!.isActive) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_detik > 0) {
          _detik--;
        } else {
          pindahsesi();
        }
      });
    });
  }

  void pause() {
    _timer?.cancel();
    setState(() {
      timerS = true;
    });
  }

  void reset() {
    _timer?.cancel();
    setState(() {
      if (_indeksSesi != null) {
        _detik = _daftarSesi[_indeksSesi!].durasi;
      }
      timerS = true;
    });
  }

  void pindahsesi() {
    _timer?.cancel();
    setState(() {
      timerS = true;
      if (_indeksSesi != null && _indeksSesi! < _daftarSesi.length - 1) {
        _indeksSesi = _indeksSesi! + 1;
        _detik = _daftarSesi[_indeksSesi!].durasi;
      } else {
        _indeksSesi = null;
        _detik = 0;
      }
    });
  }

  void lewati() {
    _timer?.cancel();
    setState(() {
      if (_indeksSesi == null) {
        _indeksSesi = 0;
        _detik = _daftarSesi[0].durasi;
      } else if (_indeksSesi! < _daftarSesi.length - 1) {
        _indeksSesi = _indeksSesi! + 1;
        _detik = _daftarSesi[_indeksSesi!].durasi;
      } else {
        _indeksSesi = null;
        _detik = 0;
      }
      timerS = true;
    });
  }

  void pilihSesi(int index) {
    _timer?.cancel();
    setState(() {
      _indeksSesi = index;
      _detik = _daftarSesi[index].durasi;
      timerS = true;
    });
  }

  String _formatWaktu(int detikTotal) {
    final int menit = detikTotal ~/ 60;
    final int detik = detikTotal % 60;

    final String stringMenit = menit.toString().padLeft(2, '0');
    final String stringDetik = detik.toString().padLeft(2, '0');

    return '$stringMenit:$stringDetik';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // timer card
          Card(
            margin: EdgeInsets.zero,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      _indeksSesi == null
                          ? 'Pilih sesi'
                          : _daftarSesi[_indeksSesi!].nama,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _formatWaktu(_detik),
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _indeksSesi == null
                          ? 'Sesi belum dipilih'
                          : 'Sesi ${_indeksSesi! + 1} / ${_daftarSesi.length}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // tombol
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: timerS ? start : pause,
                  style: FilledButton.styleFrom(
                    backgroundColor: timerS
                        ? const Color.fromARGB(255, 0, 142, 0)
                        : const Color.fromARGB(255, 147, 17, 17),
                    padding: const EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(timerS ? "Mulai" : "Jeda"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: reset,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 88, 88, 88),
                    padding: const EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Reset"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: lewati,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 88, 88, 88),
                    padding: const EdgeInsets.all(10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Lewati"),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // daftar sesi
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Daftar Sesi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              itemCount: _daftarSesi.length,
              itemBuilder: (context, index) {
                final bool isAktif = index == _indeksSesi;

                return InkWell(
                  onTap: () => pilihSesi(index),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isAktif
                          ? Colors.orange.shade200
                          : Colors.grey.shade100,
                      border: Border.all(
                        color: isAktif
                            ? Colors.orange.shade800
                            : Colors.grey.shade400,
                        width: isAktif ? 2.0 : 1.0,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            if (isAktif) ...[
                              const Icon(
                                Icons.play_arrow, 
                                size: 16,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              _daftarSesi[index].nama,
                              style: TextStyle(
                                fontWeight: isAktif
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isAktif ? Colors.black : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${_daftarSesi[index].durasi} Detik',
                          style: TextStyle(
                            fontWeight: isAktif
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isAktif ? Colors.black87 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}