import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await bukaDatabaseKeuangan();
  runApp(AplikasiKeuangan(db: db));
}

// ---------- 1. Model: objek Dart <-> baris tabel transaksi ----------
class Transaksi {
  final int? id; // null = belum disimpan (dibuat otomatis oleh SQLite)
  final String keterangan;
  final int nominal; // Rupiah bilangan bulat -> INTEGER
  final DateTime tanggal; // DateTime -> INTEGER (milidetik sejak epoch)
  final bool isPemasukan; // bool -> INTEGER (1 = pemasukan, 0 = pengeluaran)

  const Transaksi({
    this.id,
    required this.keterangan,
    required this.nominal,
    required this.tanggal,
    required this.isPemasukan,
  });

  // Kunci Map harus sama persis dengan nama kolom di tabel transaksi.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'keterangan': keterangan,
      'nominal': nominal,
      'tanggal': tanggal.millisecondsSinceEpoch,
      'is_pemasukan': isPemasukan ? 1 : 0,
    };
  }

  factory Transaksi.fromMap(Map<String, Object?> m) {
    return Transaksi(
      id: m['id'] as int,
      keterangan: m['keterangan'] as String,
      nominal: m['nominal'] as int,
      tanggal: DateTime.fromMillisecondsSinceEpoch(m['tanggal'] as int),
      isPemasukan: m['is_pemasukan'] == 1,
    );
  }
}

// ---------- 2. Membuat database dan tabel transaksi ----------
Future<Database> bukaDatabaseKeuangan() async {
  return openDatabase(
    p.join(await getDatabasesPath(), 'keuangan.db'),
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE transaksi('
        'id INTEGER PRIMARY KEY, '
        'keterangan TEXT NOT NULL, '
        'nominal INTEGER NOT NULL, '
        'tanggal INTEGER NOT NULL, '
        'is_pemasukan INTEGER NOT NULL)',
      );
    },
    version: 1,
  );
}

// ---------- 3. Tampilan Aplikasi ----------
class AplikasiKeuangan extends StatelessWidget {
  final Database db;
  const AplikasiKeuangan({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HalamanKeuangan(db: db),
    );
  }
}

class HalamanKeuangan extends StatefulWidget {
  final Database db;
  const HalamanKeuangan({super.key, required this.db});

  @override
  State<HalamanKeuangan> createState() => _HalamanKeuanganState();
}

class _HalamanKeuanganState extends State<HalamanKeuangan> {
  List<Transaksi> _daftar = [];
  String _tipe = '-';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  // Membaca semua baris dari tabel transaksi dan memeriksa typeof()
  Future<void> _muat() async {
    final maps = await widget.db.query('transaksi', orderBy: 'id');
    final tipe = await widget.db.rawQuery(
      'SELECT typeof(keterangan) AS a, typeof(nominal) AS b, '
      'typeof(tanggal) AS c, typeof(is_pemasukan) AS d '
      'FROM transaksi LIMIT 1',
    );
    if (!mounted) return;
    setState(() {
      _daftar = maps.map(Transaksi.fromMap).toList();
      _tipe = tipe.isEmpty
          ? 'tabel masih kosong'
          : 'keterangan=${tipe.first['a']}, nominal=${tipe.first['b']}, '
              'tanggal=${tipe.first['c']}, is_pemasukan=${tipe.first['d']}';
    });
  }

  // Menambah contoh baris transaksi secara bergantian (pemasukan & pengeluaran)
  Future<void> _tambah() async {
    final no = _daftar.length + 1;
    final pemasukan = no.isOdd; // Ganjil = pemasukan, Genap = pengeluaran

    final transaksi = Transaksi(
      keterangan: pemasukan ? 'Pemasukan contoh $no' : 'Pengeluaran contoh $no',
      nominal: pemasukan ? 500000 * no : 75000 * no,
      tanggal: DateTime.now().add(Duration(days: no - 1)),
      isPemasukan: pemasukan,
    );

    await widget.db.insert('transaksi', transaksi.toMap());
    await _muat();
  }

  // Menghapus semua baris pada tabel transaksi
  Future<void> _kosongkan() async {
    await widget.db.delete('transaksi');
    await _muat();
  }

  String _tanggal(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Keuangan'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan tabel',
            icon: const Icon(Icons.delete_sweep),
            onPressed: _kosongkan,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah transaksi',
        onPressed: _tambah,
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Jumlah baris: ${_daftar.length}\n'
              'Tipe tersimpan (typeof): $_tipe',
            ),
          ),
          Expanded(
            child: _daftar.isEmpty
                ? const Center(child: Text('Belum ada transaksi. Tekan +'))
                : ListView.builder(
                    itemCount: _daftar.length,
                    itemBuilder: (context, i) {
                      final tr = _daftar[i];
                      return ListTile(
                        leading: Icon(
                          tr.isPemasukan
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color: tr.isPemasukan ? Colors.green : Colors.red,
                        ),
                        title: Text('${tr.id}. ${tr.keterangan}'),
                        subtitle: Text(
                          'Rp ${tr.nominal} · ${_tanggal(tr.tanggal)} · '
                          '${tr.isPemasukan ? "Pemasukan" : "Pengeluaran"}',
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