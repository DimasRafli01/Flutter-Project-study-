import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await bukaDatabase();
  runApp(AplikasiCatatanBelajar(db: db));
}

// ---------- 1. Membuat database dan skema ----------
Future<Database> bukaDatabase() async {
  return openDatabase(
    p.join(await getDatabasesPath(), 'catatan_belajar.db'),
    // Mengaktifkan validasi Foreign Key & ON DELETE CASCADE di SQLite
    onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    },
    onCreate: (db, version) async {
      // 1. Tabel Master Mata Kuliah2020202
      await db.execute(
        'CREATE TABLE matkul('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'kode TEXT NOT NULL, '
        'nama TEXT NOT NULL)',
      );

      // 2. Tabel Catatan Belajar (Relasi One-to-Many dengan matkul)
      await db.execute(
        'CREATE TABLE catatan('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'matkul_id INTEGER NOT NULL, '
        'judul TEXT NOT NULL, '
        'isi TEXT NOT NULL, '
        'waktu_dibuat TEXT NOT NULL, '
        'is_penting INTEGER NOT NULL DEFAULT 0, '
        'FOREIGN KEY (matkul_id) REFERENCES matkul(id) ON DELETE CASCADE)',
      );

      // --- Mengisi Data Awal (Dummy Data) ---
      await db.insert('matkul', {
        'id': 1,
        'kode': 'TRPL302',
        'nama': 'Pemrograman Mobile',
      });
      await db.insert('matkul', {
        'id': 2,
        'kode': 'TRPL204',
        'nama': 'Basis Data Lanjut',
      });
      await db.insert('matkul', {
        'id': 3,
        'kode': 'TRPL105',
        'nama': 'Struktur Data',
      });

      await db.insert('catatan', {
        'matkul_id': 1,
        'judul': 'Lifecycle StatefulWidget',
        'isi': 'initState() dipanggil sekali saat widget dibuat. Jangan panggil Future langsung di dalam build().',
        'waktu_dibuat': '2026-11-18 08:00',
        'is_penting': 1,
      });
      await db.insert('catatan', {
        'matkul_id': 2,
        'judul': 'Normalisasi & Foreign Key',
        'isi': 'SQLite butuh PRAGMA foreign_keys = ON agar constraint ON DELETE CASCADE berjalan aktif.',
        'waktu_dibuat': '2026-11-17 14:30',
        'is_penting': 1,
      });
      await db.insert('catatan', {
        'matkul_id': 3,
        'judul': 'Perbedaan Stack dan Queue',
        'isi': 'Stack menggunakan prinsip LIFO (Last In First Out), sedangkan Queue menggunakan FIFO (First In First Out).',
        'waktu_dibuat': '2026-11-16 10:15',
        'is_penting': 0,
      });
    },
    version: 1,
  );
}

// ---------- 2. Model & Query Pembacaan Data ----------
class DataLayar {
  final Map<String, List<Map<String, Object?>>> skema;
  final List<Map<String, Object?>> catatan;
  final List<Map<String, Object?>> daftarMatkul;
  const DataLayar(this.skema, this.catatan, this.daftarMatkul);

  // const DataLayar(this.skema, this.catatan, this.daftarMatkul);
}

Future<DataLayar> muatData(Database db) async {
  final skema = <String, List<Map<String, Object?>>>{};
  for (final tabel in ['matkul', 'catatan']) {
    skema[tabel] = await db.rawQuery('PRAGMA table_info($tabel)');
  }

  // Mengambil catatan beserta nama mata kuliah, diurutkan dari yang penting & terbaru
  final catatan = await db.rawQuery('''
    SELECT 
      catatan.*, 
      matkul.kode AS kode_matkul, 
      matkul.nama AS nama_matkul
    FROM catatan
    INNER JOIN matkul ON catatan.matkul_id = matkul.id
    ORDER BY catatan.is_penting DESC, catatan.id DESC
  ''');

  final daftarMatkul = await db.query('matkul');

  return DataLayar(skema, catatan, daftarMatkul);
}

// ---------- 3. Tampilan Aplikasi ----------
class AplikasiCatatanBelajar extends StatelessWidget {
  final Database db;
  const AplikasiCatatanBelajar({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: HalamanCatatan(db: db),
    );
  }
}

class HalamanCatatan extends StatefulWidget {
  final Database db;
  const HalamanCatatan({super.key, required this.db});

  @override
  State<HalamanCatatan> createState() => _HalamanCatatanState();
}

class _HalamanCatatanState extends State<HalamanCatatan> {
  late Future<DataLayar> _data;

  @override
  void initState() {
    super.initState();
    _segarkanData();
  }

  void _segarkanData() {
    setState(() {
      _data = muatData(widget.db);
    });
  }

  // Mengubah status penting (1 <-> 0) langsung di database
  Future<void> _togglePenting(int id, int statusSaatIni) async {
    final statusBaru = statusSaatIni == 1 ? 0 : 1;
    await widget.db.update(
      'catatan',
      {'is_penting': statusBaru},
      where: 'id = ?',
      whereArgs: [id],
    );
    _segarkanData();
  }

  // Dialog untuk menambah catatan baru
  void _tampilkanFormTambah(List<Map<String, Object?>> daftarMatkul) {
    final judulController = TextEditingController();
    final isiController = TextEditingController();
    int matkulTerpilih = daftarMatkul.first['id'] as int;
    bool isPenting = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Tambah Catatan Belajar'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: matkulTerpilih,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Mata Kuliah',
                      ),
                      items: daftarMatkul.map((m) {
                        return DropdownMenuItem<int>(
                          value: m['id'] as int,
                          child: Text(
                            overflow: TextOverflow.ellipsis,
                            '${m['kode']} - ${m['nama']}',
                            maxLines: 1,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null)
                          setStateDialog(() => matkulTerpilih = val);
                      },
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: judulController,
                      decoration: const InputDecoration(
                        labelText: 'Judul Catatan',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: isiController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Isi Catatan',
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tandai Penting'),
                      value: isPenting,
                      onChanged: (val) {
                        setStateDialog(() => isPenting = val ?? false);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (judulController.text.trim().isEmpty ||
                        isiController.text.trim().isEmpty)
                      return;

                    final now = DateTime.now();
                    final waktuFormat =
                        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
                        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

                    await widget.db.insert('catatan', {
                      'matkul_id': matkulTerpilih,
                      'judul': judulController.text.trim(),
                      'isi': isiController.text.trim(),
                      'waktu_dibuat': waktuFormat,
                      'is_penting': isPenting ? 1 : 0,
                    });

                    if (mounted) Navigator.pop(ctx);
                    _segarkanData();
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DataLayar>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Catatan Belajar'),
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _tampilkanFormTambah(data.daftarMatkul),
            icon: const Icon(Icons.add),
            label: const Text('Catatan'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
            children: [
              // Bagian 1: Informasi Skema Tabel
              ExpansionTile(
                title: const Text(
                  'Lihat Skema Database SQLite',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                children: [
                  for (final entri in data.skema.entries)
                    Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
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
                ],
              ),
              const Divider(height: 24),

              // Bagian 2: Daftar Catatan Belajar
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'Daftar Catatan Mata Kuliah',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              for (final c in data.catatan)
                Card(
                  elevation: c['is_penting'] == 1 ? 2 : 0.5,
                  color: c['is_penting'] == 1 ? Colors.amber.shade50 : null,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${c['judul']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Chip(
                          label: Text(
                            '${c['kode_matkul']}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('${c['isi']}'),
                        const SizedBox(height: 8),
                        Text(
                          '${c['nama_matkul']} · Dibuat: ${c['waktu_dibuat']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: 'Tandai Penting',
                      icon: Icon(
                        c['is_penting'] == 1 ? Icons.star : Icons.star_border,
                        color: c['is_penting'] == 1
                            ? Colors.amber.shade700
                            : Colors.grey,
                      ),
                      onPressed: () => _togglePenting(
                        c['id'] as int,
                        c['is_penting'] as int,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
