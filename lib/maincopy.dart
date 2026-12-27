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
      appBar: AppBar(title: const Text('Demo Life Cycle')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_tampil) const LifecycleDemo(),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => setState(() => _tampil = !_tampil),
              child: Text(_tampil ? 'Hapus widget' : 'Tampilkan widget'),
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
    // debugPrint('1. createState');
    return _LifecycleDemoState();
  }
}

class _LifecycleDemoState extends State<LifecycleDemo> {
  // int _hitung = 0;
  int _detik = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    debugPrint('2. initState (mounted: $mounted)');

    start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    debugPrint('3. didChangeDependencies');
  }

  @override
  void didUpdateWidget(covariant LifecycleDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    debugPrint('didUpdateWidget');
  }

  @override
  void deactivate() {
    debugPrint('deactivate');
    super.deactivate();
  }

  @override
  void dispose() {
    debugPrint('dispose');
    _timer?.cancel();
    super.dispose();
  }

  void start() {
    if (_timer != null && _timer!.isActive) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _detik++;
      });
    });
  }

  void pause() {
    _timer?.cancel();
  }

  void reset() {
    _timer?.cancel();
    setState(() {
      _detik = 0;
    });
    start();
  }

  @override
  Widget build(BuildContext context) {
    // debugPrint('4. build (hitung: $_hitung, detik: $_detik)');

    return Column(
      children: [
        Text(
          '$_detik detik',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(onPressed: start, icon: Icon(Icons.play_arrow),),
            IconButton(onPressed: pause, icon: Icon(Icons.pause_circle),),
            IconButton(onPressed: reset, icon: Icon(Icons.restore),),
            // IconButton(onPressed: pause, child: Text('Jeda')),
            // IconButton(onPressed: reset, child: Text('Ulang')),
          ],
        ),
      ],
    );
  }
}
