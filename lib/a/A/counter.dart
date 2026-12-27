import 'package:flutter/material.dart';

void main() {
  runApp(const CounterApp());
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Counter App')),
        body: const CounterBody(),
      ),
    );
  }
}

class CounterBody extends StatefulWidget {
  const CounterBody({super.key});
  @override
  State<CounterBody> createState() => _CounterBodyState();
}

class _CounterBodyState extends State<CounterBody> {
  int _jumlah = 0;

  void _tambah() {
    setState(() {
      _jumlah++;
    });
  }

  void _kurang() {
    setState(() {
      _jumlah--;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Nilai saat ini:', style: TextStyle(fontSize: 18)),
          Text('$_jumlah', style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 20),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: _tambah, child: const Text('Tambah')),
              const SizedBox(width: 10),
              ElevatedButton(onPressed: _kurang, child: const Text('Kurang')),
            ],
          ),
        ],
      ),
    );
  }
}
