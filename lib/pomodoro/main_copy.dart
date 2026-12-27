import 'dart:async';

import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: HalamanUtama()));

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});
  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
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
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_tampil) const LifecycleDemo(),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _tampil = !_tampil),
              child: Text(_tampil ? 'Hapus widget' : 'Tampilkan widget'),
            ),
            const SizedBox(height: 24),
            // Daftar Sesi 
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment
                    .start, // Rata kiri untuk teks "Daftar Sesi"
                children: [
                  const Text(
                    'Daftar Sesi',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),

                  Container(
                    width: double
                        .infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50, 
                      border: Border.all(color: Colors.black, width: 1.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween, 
                      children: [
                        Text(
                          'Belajar',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text('5 Menit', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LifecycleDemo extends StatefulWidget {
  const LifecycleDemo({super.key});
  @override
  State<LifecycleDemo> createState() {
    return _LifecycleDemoState();
  }
}

class _LifecycleDemoState extends State<LifecycleDemo> {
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
    debugPrint('2. Dispose (mounted: $mounted)');
    _timer?.cancel();
    super.dispose();
  }

  void start() {
    setState(() {
      timerS = false;
    });
    if (_timer != null && _timer!.isActive) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _detik++;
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
      _detik = 0;
      timerS = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 160,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color.fromARGB(255, 0, 0, 0), // Warna outline
              width: 2.0, // Ketebalan outline (dalam piksel)
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text('Belajar'),
              Text(
                '$_detik detik',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text('Sesi 1 / 4'),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            FilledButton(
              onPressed: timerS ? start : pause,
              style: FilledButton.styleFrom(
                backgroundColor: timerS
                    ? Color.fromARGB(255, 0, 142, 0)
                    : Color.fromARGB(255, 147, 17, 17),
                padding: EdgeInsets.all(10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(timerS ? "Mulai" : "Jeda"),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: reset,
              style: FilledButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 88, 88, 88),
                padding: EdgeInsets.all(10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text("Reset"),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: start,
              style: FilledButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 88, 88, 88),
                padding: EdgeInsets.all(10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text("Lewati"),
            ),
          ],
        ),
      ],
    );
  }
}
