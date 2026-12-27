// import 'package:flutter/material.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.orangeAccent)),
//       home: const MyHomePage(title: 'App Counter'),
//     );
//   }
// }

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key, required this.title});

//   final String title;

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   int _counter = 0;

//   void _tambah() {
//     setState(() {
//       _counter++;
//     });
//   }

//   void _kurang() {
//     setState(() {
//       _counter--;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         title: Text(widget.title),
//       ),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: .center,
//           children: [
//             const Text('Nilai saat ini :'),
//             Text(
//               '$_counter',
//               style: Theme.of(context).textTheme.headlineMedium,
//             ),
//             ElevatedButton(onPressed: _tambah, child: Text('tambah')),
//             ElevatedButton(onPressed: _kurang, child: Text('kurang')),
//           ],
//         ),
//       ),
//     );
//   }
// }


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
    p.join(await getDatabasesPath(), 'perpustakaan.db'),
    // onCreate hanya berjalan saat database PERTAMA kali dibuat.
    onCreate: (db, version) async {
      await db.execute(
        'CREATE TABLE kategori('
        'id INTEGER PRIMARY KEY, '
        'nama TEXT)',
      );
      await db.execute(
        'CREATE TABLE buku('
        'id INTEGER PRIMARY KEY, '
        'judul TEXT, '
        'penulis TEXT, '
        'penerbit TEXT, '
        'tahun INTEGER, '
        'dipinjam INTEGER, '
        'kategori_id INTEGER, '
        'FOREIGN KEY (kategori_id) REFERENCES kategori(id))',
      );
      // await db.execute(
      //   'CREATE TABLE anggota('
      //   'id INTEGER PRIMARY KEY, '
      //   'nama TEXT)',
      //   'FOREIGN KEY (kategori_id) REFERENCES kategori(id))'
      // );
      await db.execute(
        'CREATE TABLE anggota('
        'id INTEGER PRIMARY KEY, '
        'nama TEXT)',
      );
      await db.insert('kategori', {'id': 1, 'nama': 'Pemrograman'});
      await db.insert('kategori', {'id': 2, 'nama': 'Desain'});
      await db.insert('buku', {
        'id': 1,
        'judul': 'Belajar Flutter Dasar',
        'penulis': 'Tim Praktikum TRPL',
        'penerbit': 'Gramed',
        'tahun': 2024,
        'dipinjam': 0,
        'kategori_id': 1,
      });
      await db.insert('buku', {
        'id': 2,
        'judul': 'Dasar Pemrograman Dart',
        'penulis': 'Tim Praktikum TRPL',
        'penerbit': 'Gramed',
        'tahun': 2023,
        'dipinjam': 1,
        'kategori_id': 1,
      });
      await db.insert('buku', {
        'id': 3,
        'judul': 'Prinsip Desain Antarmuka',
        'penulis': 'Tim Praktikum TRPL',
        'penerbit': 'Gramed',
        'tahun': 2025,
        'dipinjam': 0,
        'kategori_id': 2,
      });
    },
    version: 1,
  );
}

// ---------- 2. Membaca skema dan isi tabel ----------
class DataLayar {
  final Map<String, List<Map<String, Object?>>> skema;
  final List<Map<String, Object?>> buku;
  const DataLayar(this.skema, this.buku);
}

Future<DataLayar> muatData(Database db) async {
  final skema = <String, List<Map<String, Object?>>>{};

  for (final tabel in ['kategori', 'buku', 'anggota']) {
    // PRAGMA table_info mengembalikan: cid, name, type, notnull, dflt_value, pk
    skema[tabel] = await db.rawQuery('PRAGMA table_info($tabel)');
  }

  // Gunakan rawQuery() bukan query()
  final buku = await db.rawQuery('''
    SELECT 
      buku.*, 
      kategori.nama AS nama_kategori 
    FROM buku
    INNER JOIN kategori ON buku.kategori_id = kategori.id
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
              for (final b in data.buku)
                ListTile(
                  title: Text('${b['judul']}'),
                  subtitle: Text(
                    'Tahun ${b['tahun']} · '
                    'Dipinjam: ${b['dipinjam'] == 1 ? 'ya' : 'tidak'} · '
                    'kategori: ${b['nama_kategori']} · '
                    'penerbit: ${b['penerbit']}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
