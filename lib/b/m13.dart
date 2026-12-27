import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await bukaDatabase();
  runApp(AplikasiPerpustakaan(db: db));
}

class Kategori {
  final int? id; // null = belum disimpan
  final String nama;

  const Kategori({this.id, required this.nama});

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nama': nama,
      };

  factory Kategori.fromMap(Map<String, Object?> m) =>
      Kategori(id: m['id'] as int, nama: m['nama'] as String);
}

class Buku {
  final int? id;
  final String judul;
  final String penulis;
  final int tahun;
  final bool dipinjam;
  final int kategoriId;

  const Buku({
    this.id,
    required this.judul,
    required this.penulis,
    required this.tahun,
    required this.dipinjam,
    required this.kategoriId,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'judul': judul,
        'penulis': penulis,
        'tahun': tahun,
        'dipinjam': dipinjam ? 1 : 0, // bool -> INTEGER
        'kategori_id': kategoriId,
      };

  factory Buku.fromMap(Map<String, Object?> m) => Buku(
        id: m['id'] as int,
        judul: m['judul'] as String,
        penulis: m['penulis'] as String,
        tahun: m['tahun'] as int,
        dipinjam: m['dipinjam'] == 1,
        kategoriId: m['kategori_id'] as int,
      );
}

Future<Database> bukaDatabase() async {
  return openDatabase(
    p.join(await getDatabasesPath(), 'perpustakaan_input.db'),
    // Mengaktifkan pengecekan foreign key (mati secara bawaan di SQLite).
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) async {
      await db.execute(
        'CREATE TABLE kategori('
        'id INTEGER PRIMARY KEY,'
        'nama TEXT NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE buku('
        'id INTEGER PRIMARY KEY,'
        'judul TEXT NOT NULL,'
        'penulis TEXT,'
        'tahun INTEGER,'
        'dipinjam INTEGER,'
        'kategori_id INTEGER NOT NULL,'
        'FOREIGN KEY (kategori_id) REFERENCES kategori(id))',
      );
    },
    version: 1,
  );
}

Future<List<Kategori>> semuaKategori(Database db) async {
  final maps = await db.query('kategori', orderBy: 'nama');
  return maps.map(Kategori.fromMap).toList();
}

Future<List<Buku>> semuaBuku(Database db) async {
  final maps = await db.query('buku', orderBy: 'id DESC');
  return maps.map(Buku.fromMap).toList();
}

class AplikasiPerpustakaan extends StatelessWidget {
  final Database db;
  const AplikasiPerpustakaan({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HalamanUtama(db: db),
    );
  }
}

class HalamanUtama extends StatefulWidget {
  final Database db;
  const HalamanUtama({super.key, required this.db});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  List<Kategori> _kategori = [];
  List<Buku> _buku = [];
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final k = await semuaKategori(widget.db);
    final b = await semuaBuku(widget.db);
    if (!mounted) return;
    setState(() {
      _kategori = k;
      _buku = b;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Input Perpustakaan')),
      body: IndexedStack(
        index: _tab,
        children: [
          FormKategori(
            db: widget.db,
            daftar: _kategori,
            onTersimpan: _muat,
          ),
          FormBuku(
            db: widget.db,
            kategori: _kategori,
            buku: _buku,
            onTersimpan: _muat,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Kategori',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: 'Buku',
          ),
        ],
      ),
    );
  }
}

class FormKategori extends StatefulWidget {
  final Database db;
  final List<Kategori> daftar;
  final Future<void> Function() onTersimpan;

  const FormKategori({
    super.key,
    required this.db,
    required this.daftar,
    required this.onTersimpan,
  });

  @override
  State<FormKategori> createState() => _FormKategoriState();
}

class _FormKategoriState extends State<FormKategori> {
  final _kunci = GlobalKey<FormState>();
  final _nama = TextEditingController();

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_kunci.currentState!.validate()) return;
    final kategori = Kategori(nama: _nama.text.trim());
    await widget.db.insert('kategori', kategori.toMap());
    _kunci.currentState!.reset();
    await widget.onTersimpan();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kategori tersimpan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Form(
          key: _kunci,
          child: Column(
            children: [
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                  labelText: 'Nama kategori',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama kategori wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _simpan,
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        Text(
          'Kategori tersimpan (${widget.daftar.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (widget.daftar.isEmpty) const Text('Belum ada kategori.'),
        for (final k in widget.daftar)
          ListTile(leading: Text('${k.id}'), title: Text(k.nama)),
      ],
    );
  }
}

class FormBuku extends StatefulWidget {
  final Database db;
  final List<Kategori> kategori;
  final List<Buku> buku;
  final Future<void> Function() onTersimpan;

  const FormBuku({
    super.key,
    required this.db,
    required this.kategori,
    required this.buku,
    required this.onTersimpan,
  });

  @override
  State<FormBuku> createState() => _FormBukuState();
}

class _FormBukuState extends State<FormBuku> {
  final _kunci = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _penulis = TextEditingController();
  final _tahun = TextEditingController();
  int? _kategoriId;
  bool _dipinjam = false;

  @override
  void dispose() {
    _judul.dispose();
    _penulis.dispose();
    _tahun.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_kunci.currentState!.validate()) return;
    final buku = Buku(
      judul: _judul.text.trim(),
      penulis: _penulis.text.trim(),
      tahun: int.parse(_tahun.text.trim()),
      dipinjam: _dipinjam,
      kategoriId: _kategoriId!,
    );
    await widget.db.insert('buku', buku.toMap());
    _kunci.currentState!.reset();
    setState(() {
      _kategoriId = null;
      _dipinjam = false;
    });
    await widget.onTersimpan();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Buku tersimpan')),
    );
  }

  String _namaKategori(int id) {
    for (final k in widget.kategori) {
      if (k.id == id) return k.nama;
    }
    return '-';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kategori.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Tambahkan minimal satu kategori di tab Kategori.'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Form(
          key: _kunci,
          child: Column(
            children: [
              TextFormField(
                controller: _judul,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Judul wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _penulis,
                decoration: const InputDecoration(
                  labelText: 'Penulis',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Penulis wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tahun,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tahun terbit',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final t = int.tryParse((v ?? '').trim());
                  if (t == null) return 'Tahun harus berupa angka';
                  if (t < 1900 || t > 2100) return 'Tahun harus 1900-2100';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _kategoriId,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final k in widget.kategori)
                    DropdownMenuItem<int>(value: k.id, child: Text(k.nama)),
                ],
                onChanged: (v) => setState(() => _kategoriId = v),
                validator: (v) => v == null ? 'Pilih kategori' : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sedang dipinjam'),
                value: _dipinjam,
                onChanged: (v) => setState(() => _dipinjam = v),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _simpan,
                  child: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        Text(
          'Buku tersimpan (${widget.buku.length})',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (widget.buku.isEmpty) const Text('Belum ada buku.'),
        for (final b in widget.buku)
          ListTile(
            title: Text(b.judul),
            subtitle: Text(
              '${b.penulis} · ${b.tahun} · ${_namaKategori(b.kategoriId)} · '
              'Dipinjam: ${b.dipinjam ? 'ya' : 'tidak'}',
            ),
          ),
      ],
    );
  }
}