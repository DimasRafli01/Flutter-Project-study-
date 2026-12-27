import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum memakai plugin (sqflite) di main() yang async.
  WidgetsFlutterBinding.ensureInitialized();
  final db = await bukaDatabase();
  runApp(AplikasiSkema(db: db));
}

// ---------- 1. Membuat database dan skema ----------
Future<Database> bukaDatabase() async {
  return openDatabase(
    p.join(await getDatabasesPath(), 'akademik.db'),
    // onCreate hanya berjalan saat database PERTAMA kali dibuat.
    onCreate: (db, version) async {
      // 1. Tabel Semester
      await db.execute(
        'CREATE TABLE semester('
        'id INTEGER PRIMARY KEY, '
        'nama TEXT)',
      );

      // 2. Tabel SKS (Master bobot SKS)
      await db.execute(
        'CREATE TABLE sks('
        'id INTEGER PRIMARY KEY, '
        'jumlah INTEGER, '
        'keterangan TEXT)',
      );

      // 3. Tabel Matkul (Berelasi dengan semester dan sks)
      await db.execute(
        'CREATE TABLE matkul('
        'id INTEGER PRIMARY KEY, '
        'kode TEXT, '
        'nama TEXT, '
        'dosen TEXT, '
        'semester_id INTEGER, '
        'sks_id INTEGER, '
        'FOREIGN KEY (semester_id) REFERENCES semester(id), '
        'FOREIGN KEY (sks_id) REFERENCES sks(id))',
      );

      // --- Mengisi Data Awal (Dummy Data) ---
      await db.insert('semester', {'id': 1, 'nama': 'Semester 1'});
      await db.insert('semester', {'id': 2, 'nama': 'Semester 2'});
      await db.insert('semester', {'id': 3, 'nama': 'Semester 3'});

      await db.insert('sks', {'id': 1, 'jumlah': 2, 'keterangan': 'Teori'});
      await db.insert('sks', {'id': 2, 'jumlah': 3, 'keterangan': 'Teori & Praktikum'});
      await db.insert('sks', {'id': 3, 'jumlah': 4, 'keterangan': 'Praktikum Penuh'});

      await db.insert('matkul', {
        'id': 1,
        'kode': 'TRPL101',
        'nama': 'Algoritma & Pemrograman',
        'dosen': 'Budi Santoso, M.Kom',
        'semester_id': 1,
        'sks_id': 2,
      });
      await db.insert('matkul', {
        'id': 2,
        'kode': 'TRPL204',
        'nama': 'Basis Data Lanjut',
        'dosen': 'Siti Aminah, M.T',
        'semester_id': 2,
        'sks_id': 2,
      });
      await db.insert('matkul', {
        'id': 3,
        'kode': 'TRPL302',
        'nama': 'Pemrograman Mobile (Flutter)',
        'dosen': 'Tim Praktikum TRPL',
        'semester_id': 3,
        'sks_id': 3,
      });
    },
    version: 1,
  );
}

// ---------- 2. Membaca skema dan isi tabel ----------
class DataLayar {
  final Map<String, List<Map<String, Object?>>> skema;
  final List<Map<String, Object?>> matkul;
  const DataLayar(this.skema, this.matkul);
}

Future<DataLayar> muatData(Database db) async {
  final skema = <String, List<Map<String, Object?>>>{};

  for (final tabel in ['kategori', 'buku', 'anggota']) {
    // PRAGMA table_info mengembalikan: cid, name, type, notnull, dflt_value, pk
    skema[tabel] = await db.rawQuery('PRAGMA table_info($tabel)');
  }
  final buku = await db.query('''
    SELECT 
      matkul.*, 
      semester.nama AS nama_semester,
      sks.jumlah AS jumlah_sks,
      sks.keterangan AS ket_sks
    FROM matkul
    INNER JOIN semester ON matkul.semester_id = semester.id
    INNER JOIN sks ON matkul.sks_id = sks.id
  ''');
  return DataLayar(skema, buku);
}

// ---------- 3. Tampilan ----------
class AplikasiSkema extends StatelessWidget {
  final Database db;
  const AplikasiSkema({super.key, required this.db});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HalamanSkema(db: db),
    );
  }
}

class HalamanSkema extends StatefulWidget {
  final Database db;
  const HalamanSkema({super.key, required this.db});
  @override
  State<HalamanSkema> createState() => _HalamanSkemaState();
}

class _HalamanSkemaState extends State<HalamanSkema> {
  late final Future<DataLayar> _data;
  @override
  void initState() {
    super.initState();
    // Future dibuat SEKALI di initState, bukan di build().
    _data = muatData(widget.db);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skema Perpustakaan')),
      body: FutureBuilder<DataLayar>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final entri in data.skema.entries)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tabel ${entri.key}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        for (final kol in entri.value)
                          Text(
                            '${kol['name']} : ${kol['type']}'
                            '${kol['pk'] == 1 ? ' (PRIMARY KEY)' : ''}',
                          ),
                      ],
                    ),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
                child: Text('Isi tabel buku'),
              ),
              for (final m in data.matkul)
                ListTile(
                  title: Text('${m['kode']} - ${m['nama']}'),
                  subtitle: Text(
                    '${m['nama_semester']} · '
                    '${m['jumlah_sks']} SKS (${m['ket_sks']}) · '
                    'Dosen: ${m['dosen']}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
