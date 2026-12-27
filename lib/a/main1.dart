import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await bukaDatabase();
  runApp(AplikasiTugas(db: db));
}

// ---------- 1. Model: objek Dart <-> baris tabel ----------
class Tugas {
  final int? id;
  final String judul;
  final String mataKuliah;
  final DateTime tenggat;
  final bool selesai;
  final double bobot;
  final String? catatan; // Tantangan 1: boleh null/kosong
  final int prioritas; // Tantangan 2: default 1

  const Tugas({
    this.id,
    required this.judul,
    required this.mataKuliah,
    required this.tenggat,
    required this.selesai,
    required this.bobot,
    this.catatan,
    this.prioritas = 1,
  });

  // Kunci Map harus sama dengan nama kolom di tabel.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'judul': judul,
      'mata_kuliah': mataKuliah,
      // Tantangan 3: DateTime -> TEXT (ISO 8601)
      'tenggat': tenggat.toIso8601String(),
      'selesai': selesai ? 1 : 0, // bool -> INTEGER 0/1
      'bobot': bobot, // double -> REAL
      'catatan': catatan, // Tantangan 1: String? -> TEXT/NULL
      // Tantangan 2: 'prioritas' sengaja tidak diisi agar memakai DEFAULT 1 dari SQLite
    };
  }

  factory Tugas.fromMap(Map<String, Object?> m) {
    return Tugas(
      id: m['id'] as int,
      judul: m['judul'] as String,
      mataKuliah: m['mata_kuliah'] as String,
      // Tantangan 3: TEXT (ISO 8601) -> DateTime
      tenggat: DateTime.parse(m['tenggat'] as String),
      selesai: m['selesai'] == 1,
      bobot: (m['bobot'] as num).toDouble(),
      // Tantangan 1: membaca kolom catatan yang bisa null
      catatan: m['catatan'] as String?,
      // Tantangan 2: membaca nilai prioritas (otomatis terisi 1 oleh SQLite)
      prioritas: (m['prioritas'] as int?) ?? 1,
    );
  }
}

// ---------- 2. Membuat database dan tabel ----------
Future<Database> bukaDatabase() async {
  return openDatabase(
    p.join(await getDatabasesPath(), 'tugas.db'),
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE tugas('
        'id INTEGER PRIMARY KEY, '
        'judul TEXT NOT NULL, '
        'mata_kuliah TEXT, '
        'tenggat TEXT, ' // Tantangan 3: diubah menjadi TEXT
        'selesai INTEGER, '
        'bobot REAL, '
        'catatan TEXT, ' // Tantangan 1: kolom catatan boleh kosong
        'prioritas INTEGER DEFAULT 1)', // Tantangan 2: default 1
      );
    },
    version: 1,
  );
}

// ---------- 3. Tampilan ----------
class AplikasiTugas extends StatelessWidget {
  final Database db;
  const AplikasiTugas({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HalamanTugas(db: db),
    );
  }
}

class HalamanTugas extends StatefulWidget {
  final Database db;
  const HalamanTugas({super.key, required this.db});

  @override
  State<HalamanTugas> createState() => _HalamanTugasState();
}

class _HalamanTugasState extends State<HalamanTugas> {
  List<Tugas> _daftar = [];
  String _tipe = '-';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  // Membaca semua baris, lalu mengubahnya menjadi objek Tugas.
  Future<void> _muat() async {
    final maps = await widget.db.query('tugas', orderBy: 'id');
    // Memeriksa tipe nilai aktual termasuk kolom baru
    final tipe = await widget.db.rawQuery(
      'SELECT typeof(tenggat) AS a, typeof(selesai) AS b, '
      'typeof(bobot) AS c, typeof(catatan) AS d, typeof(prioritas) AS e '
      'FROM tugas LIMIT 1',
    );
    if (!mounted) return;
    setState(() {
      _daftar = maps.map(Tugas.fromMap).toList();
      _tipe = tipe.isEmpty
          ? 'tabel masih kosong'
          : 'tenggat=${tipe.first['a']}, selesai=${tipe.first['b']}, '
                'bobot=${tipe.first['c']}, catatan=${tipe.first['d']}, '
                'prioritas=${tipe.first['e']}';
    });
  }

  Future<void> _tambah() async {
    final no = _daftar.length + 1;
    final tugas = Tugas(
      judul: 'Tugas contoh $no',
      mataKuliah: 'Aplikasi Mobile',
      tenggat: DateTime.now().add(Duration(days: no)),
      selesai: no.isEven,
      bobot: 5.0 * no,
      // Baris ganjil catatan null, baris genap ada catatannya
      catatan: no.isEven ? 'Kumpulkan via LMS' : null,
    );
    await widget.db.insert('tugas', tugas.toMap());
    await _muat();
  }

  // Tantangan 5: Menguji penyimpanan judul bernilai null
  Future<void> _ujiJudulNull() async {
    try {
      await widget.db.insert('tugas', {
        'judul': null, // Melanggar constraint NOT NULL
        'mata_kuliah': 'Aplikasi Mobile',
        'tenggat': DateTime.now().toIso8601String(),
        'selesai': 0,
        'bobot': 10.0,
      });
    } catch (e) {
      debugPrint('ERROR TANTANGAN 5: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal insert: $e'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _kosongkan() async {
    await widget.db.delete('tugas');
    await _muat();
  }

  String _tanggal(DateTime d) => '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        actions: [
          IconButton(
            tooltip: 'Uji judul null (Tantangan 5)',
            icon: const Icon(Icons.bug_report),
            onPressed: _ujiJudulNull,
          ),
          IconButton(
            tooltip: 'Kosongkan tabel',
            icon: const Icon(Icons.delete_sweep),
            onPressed: _kosongkan,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah baris',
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
                ? const Center(child: Text('Belum ada baris. Tekan +'))
                : ListView.builder(
                    itemCount: _daftar.length,
                    itemBuilder: (context, i) {
                      final t = _daftar[i];
                      return ListTile(
                        title: Text(
                          '${t.id}. ${t.judul} (Prioritas: ${t.prioritas})',
                        ),
                        subtitle: Text(
                          '${t.mataKuliah} · tenggat ${_tanggal(t.tenggat)} · '
                          'bobot ${t.bobot}%\n'
                          'Catatan: ${t.catatan ?? "-"}',
                        ),
                        isThreeLine: true,
                        trailing: Icon(
                          t.selesai
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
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
