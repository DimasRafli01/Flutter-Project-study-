import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TokoAksesorisApp());
}

// ============================================================================
// 1. DATABASE HELPER (SQLite / sqflite - Sesuai ERD Baru)
// ============================================================================
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    // Menggunakan nama db baru agar struktur 6 tabel langsung terbentuk
    _database = await _initDB('toko_aksesoris_v2.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Tabel user (role: 1 = Admin, 0 = Kasir)
    await db.execute('''
      CREATE TABLE user (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_user TEXT NOT NULL,
        password TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        no_telp TEXT NOT NULL,
        role INTEGER NOT NULL
      )
    ''');

    // 2. Tabel kategori
    await db.execute('''
      CREATE TABLE kategori (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_kategori TEXT NOT NULL
      )
    ''');

    // 3. Tabel produk
    await db.execute('''
      CREATE TABLE produk (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_produk TEXT NOT NULL,
        id_kategori INTEGER NOT NULL,
        stok INTEGER NOT NULL,
        harga INTEGER NOT NULL,
        FOREIGN KEY (id_kategori) REFERENCES kategori (id) ON DELETE RESTRICT
      )
    ''');

    // 4. Tabel pelanggan
    await db.execute('''
      CREATE TABLE pelanggan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pelanggan TEXT NOT NULL,
        no_telp TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');

    // 5. Tabel transaksi
    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_pelanggan INTEGER NOT NULL,
        id_kasir INTEGER NOT NULL,
        tanggal_transaksi TEXT NOT NULL,
        FOREIGN KEY (id_pelanggan) REFERENCES pelanggan (id) ON DELETE RESTRICT,
        FOREIGN KEY (id_kasir) REFERENCES user (id) ON DELETE RESTRICT
      )
    ''');

    // 6. Tabel detail_transaksi
    await db.execute('''
      CREATE TABLE detail_transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_transaksi INTEGER NOT NULL,
        id_produk INTEGER NOT NULL,
        harga_satuan INTEGER NOT NULL,
        jumlah_beli INTEGER NOT NULL,
        FOREIGN KEY (id_transaksi) REFERENCES transaksi (id) ON DELETE CASCADE,
        FOREIGN KEY (id_produk) REFERENCES produk (id) ON DELETE RESTRICT
      )
    ''');

    // --- SEEDING DATA AWAL ---
    // Akun Admin & Kasir default
    await db.execute('''
      INSERT INTO user (nama_user, password, email, no_telp, role) VALUES 
      ('Administrator', '123', 'admin@toko.com', '081200000001', 1),
      ('Budi Kasir', '123', 'kasir@toko.com', '081200000002', 0)
    ''');

    // Kategori awal
    await db.execute('''
      INSERT INTO kategori (nama_kategori) VALUES 
      ('Charger'),
      ('Audio'),
      ('Casing'),
      ('Pelindung Layar')
    ''');

    // Produk awal
    await db.execute('''
      INSERT INTO produk (nama_produk, id_kategori, stok, harga) VALUES 
      ('Charger Fast Charging 20W', 1, 15, 75000),
      ('Earphone Type C', 2, 10, 55000),
      ('Softcase Bening Anti Crack', 3, 30, 25000),
      ('Tempered Glass Full Cover', 4, 25, 35000)
    ''');

    // Pelanggan awal
    await db.execute('''
      INSERT INTO pelanggan (nama_pelanggan, no_telp, email) VALUES 
      ('Pelanggan Umum', '-', '-'),
      ('Dimas Rafli', '081234567890', 'dimas@email.com'),
      ('Andi Pratama', '081298765432', 'andi@email.com')
    ''');
  }

  // --- AUTH & CRUD USER (KASIR) ---
  Future? loginUser(String email, String password) async {
    final db = await instance.database;
    final res = await db.query(
      'user',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim(), password],
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<List> getAllKasir() async {
    final db = await instance.database;
    return await db.query('user', where: 'role = 0', orderBy: 'id DESC');
  }

  Future<int> insertKasir(Map<String, dynamic> row) async {
    final db = await instance.database;
    row['role'] = 0; // Pastikan role selalu 0 (Kasir)
    return await db.insert('user', row);
  }

  Future<int> updateKasir(int id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update('user', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteKasir(int id) async {
    final db = await instance.database;
    return await db.delete('user', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD KATEGORI ---
  Future<List> getAllKategori() async {
    final db = await instance.database;
    return await db.query('kategori', orderBy: 'id DESC');
  }

  Future<int> insertKategori(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('kategori', row);
  }

  Future<int> updateKategori(int id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update('kategori', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteKategori(int id) async {
    final db = await instance.database;
    return await db.delete('kategori', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD PRODUK (JOIN KATEGORI) ---
  Future<List> getAllProdukJoin() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT p.*, k.nama_kategori 
      FROM produk p
      INNER JOIN kategori k ON p.id_kategori = k.id
      ORDER BY p.id DESC
    ''');
  }

  Future<int> insertProduk(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('produk', row);
  }

  Future<int> updateProduk(int id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update('produk', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteProduk(int id) async {
    final db = await instance.database;
    return await db.delete('produk', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD PELANGGAN ---
  Future<List> getAllPelanggan() async {
    final db = await instance.database;
    return await db.query('pelanggan', orderBy: 'id DESC');
  }

  Future<int> insertPelanggan(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('pelanggan', row);
  }

  Future<int> updatePelanggan(int id, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.update('pelanggan', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deletePelanggan(int id) async {
    final db = await instance.database;
    return await db.delete('pelanggan', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD TRANSAKSI & DETAIL TRANSAKSI ---
  Future<void> insertTransaksiLengkap({
    required int idPelanggan,
    required int idKasir,
    required String tanggal,
    required List items,
  }) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      // 1. Simpan ke tabel transaksi
      final idTransaksi = await txn.insert('transaksi', {
        'id_pelanggan': idPelanggan,
        'id_kasir': idKasir,
        'tanggal_transaksi': tanggal,
      });

      // 2. Simpan tiap item ke detail_transaksi & kurangi stok produk
      for (final item in items) {
        await txn.insert('detail_transaksi', {
          'id_transaksi': idTransaksi,
          'id_produk': item['id_produk'],
          'harga_satuan': item['harga_satuan'],
          'jumlah_beli': item['jumlah_beli'],
        });

        await txn.rawUpdate(
          'UPDATE produk SET stok = stok - ? WHERE id = ?',
          [item['jumlah_beli'], item['id_produk']],
        );
      }
    });
  }

  Future<List> getAllTransaksiJoin() async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT 
        t.id,
        t.tanggal_transaksi,
        pl.nama_pelanggan,
        u.nama_user AS nama_kasir,
        COALESCE(SUM(dt.harga_satuan * dt.jumlah_beli), 0) AS total_bayar,
        COALESCE(SUM(dt.jumlah_beli), 0) AS total_item
      FROM transaksi t
      INNER JOIN pelanggan pl ON t.id_pelanggan = pl.id
      INNER JOIN user u ON t.id_kasir = u.id
      LEFT JOIN detail_transaksi dt ON t.id = dt.id_transaksi
      GROUP BY t.id
      ORDER BY t.id DESC
    ''');
  }

  Future<List> getDetailTransaksi(int idTransaksi) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT 
        dt.*,
        pr.nama_produk,
        (dt.harga_satuan * dt.jumlah_beli) AS subtotal
      FROM detail_transaksi dt
      INNER JOIN produk pr ON dt.id_produk = pr.id
      WHERE dt.id_transaksi = ?
    ''', [idTransaksi]);
  }

  Future<void> deleteTransaksi(int idTransaksi) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      // Kembalikan stok seluruh produk pada detail transaksi ini
      final details = await txn.query(
        'detail_transaksi',
        where: 'id_transaksi = ?',
        whereArgs: [idTransaksi],
      );
      for (final d in details) {
        await txn.rawUpdate(
          'UPDATE produk SET stok = stok + ? WHERE id = ?',
          [d['jumlah_beli'], d['id_produk']],
        );
      }
      // Hapus header (detail_transaksi ikut terhapus otomatis via ON DELETE CASCADE)
      await txn.delete('transaksi', where: 'id = ?', whereArgs: [idTransaksi]);
    });
  }
}

// ============================================================================
// 2. ROOT APP & HALAMAN LOGIN
// ============================================================================
class TokoAksesorisApp extends StatelessWidget {
  const TokoAksesorisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aksesoris Ponsel Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController(text: '');
  final _passCtrl = TextEditingController(text: '');
  bool _obscurePass = true;

  Future<void> _handleLogin() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan password wajib diisi!')),
      );
      return;
    }

    final user = await DatabaseHelper.instance.loginUser(
      _emailCtrl.text,
      _passCtrl.text,
    );

    if (!mounted) return;

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainNavigationPage(currentUser: user),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login gagal! Email atau password salah.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.storefront,
                    size: 64,
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Aksesoris Ponsel Store',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  // const Text(
                  //   'Silakan login sebagai Admin atau Kasir',
                  //   textAlign: TextAlign.center,
                  //   style: TextStyle(color: Colors.grey),
                  // ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscurePass,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() => _obscurePass = !_obscurePass);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _handleLogin,
                    child: const Text(
                      'LOGIN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Default Login:\n• Admin: admin@toko.com / 123\n• Kasir: kasir@toko.com / 123',
                      style: TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 3. NAVIGASI UTAMA BERDASARKAN ROLE (ADMIN VS KASIR)
// ============================================================================
class MainNavigationPage extends StatefulWidget {
  final Map<String, dynamic> currentUser;

  const MainNavigationPage({super.key, required this.currentUser});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  bool get _isAdmin => widget.currentUser['role'] == 1;

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Menu & Halaman menyesuaikan Role
    final List<Widget> pages = _isAdmin
        ? [
            TransaksiPage(currentUser: widget.currentUser),
            const ProdukPage(isAdmin: true),
            const KategoriPage(),
            const PelangganPage(),
            const KelolaKasirPage(),
          ]
        : [
            TransaksiPage(currentUser: widget.currentUser),
            const PelangganPage(),
            const ProdukPage(isAdmin: false), // Kasir hanya bisa melihat stok
          ];

    final List<BottomNavigationBarItem> navItems = _isAdmin
        ? const [
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Transaksi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.headphones),
              label: 'Produk',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category),
              label: 'Kategori',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Pelanggan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.manage_accounts),
              label: 'Kasir',
            ),
          ]
        : const [
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Transaksi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Pelanggan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.headphones),
              label: 'Produk',
            ),
          ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text(
              'Aksesoris Ponsel Store',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              '${widget.currentUser['nama_user']} (${_isAdmin ? 'Admin' : 'Kasir'})',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.indigo,
        items: navItems,
      ),
    );
  }
}

// ============================================================================
// 4. HALAMAN KELOLA AKUN KASIR (KHUSUS ADMIN)
// ============================================================================
class KelolaKasirPage extends StatefulWidget {
  const KelolaKasirPage({super.key});

  @override
  State<KelolaKasirPage> createState() => _KelolaKasirPageState();
}

class _KelolaKasirPageState extends State<KelolaKasirPage> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telpCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  List _listKasir = [];
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final data = await DatabaseHelper.instance.getAllKasir();
    setState(() => _listKasir = data);
  }

  void _clearForm() {
    _namaCtrl.clear();
    _emailCtrl.clear();
    _telpCtrl.clear();
    _passCtrl.clear();
    setState(() => _editingId = null);
  }

  Future<void> _simpanKasir() async {
    if (_namaCtrl.text.isEmpty ||
        _emailCtrl.text.isEmpty ||
        _telpCtrl.text.isEmpty ||
        _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field akun kasir wajib diisi!')),
      );
      return;
    }

    final row = {
      'nama_user': _namaCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'no_telp': _telpCtrl.text.trim(),
      'password': _passCtrl.text,
    };

    try {
      if (_editingId == null) {
        await DatabaseHelper.instance.insertKasir(row);
      } else {
        await DatabaseHelper.instance.updateKasir(_editingId!, row);
      }
      _clearForm();
      _refreshData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan! Email sudah terdaftar.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _isiFormEdit(Map<String, dynamic> item) {
    setState(() {
      _editingId = item['id'];
      _namaCtrl.text = item['nama_user'];
      _emailCtrl.text = item['email'];
      _telpCtrl.text = item['no_telp'];
      _passCtrl.text = item['password'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _editingId == null
                      ? 'Form Tambah Akun Kasir'
                      : 'Edit Akun Kasir (ID: $_editingId)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _namaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Kasir',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _telpCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'No. Telp',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Login',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _passCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _simpanKasir,
                        icon: Icon(
                          _editingId == null ? Icons.person_add : Icons.update,
                        ),
                        label: Text(
                          _editingId == null
                              ? 'Tambah Kasir'
                              : 'Update Akun Kasir',
                        ),
                      ),
                    ),
                    if (_editingId != null) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _clearForm,
                        child: const Text('Batal'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Daftar Akun Kasir:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: _listKasir.isEmpty
              ? const Center(child: Text('Belum ada akun kasir.'))
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('Nama Kasir')),
                        DataColumn(label: Text('Email')),
                        DataColumn(label: Text('No. Telp')),
                        DataColumn(label: Text('Aksi')),
                      ],
                      rows: _listKasir.map((item) {
                        return DataRow(
                          cells: [
                            DataCell(Text(item['id'].toString())),
                            DataCell(Text(item['nama_user'])),
                            DataCell(Text(item['email'])),
                            DataCell(Text(item['no_telp'])),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                      size: 20,
                                    ),
                                    onPressed: () => _isiFormEdit(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await DatabaseHelper.instance
                                            .deleteKasir(item['id']);
                                        _refreshData();
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Tidak bisa dihapus: Kasir sudah memiliki riwayat transaksi.',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

// ============================================================================
// 5. HALAMAN TABEL KATEGORI (KHUSUS ADMIN)
// ============================================================================
class KategoriPage extends StatefulWidget {
  const KategoriPage({super.key});

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  final _namaCtrl = TextEditingController();
  List _listKategori = [];
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final data = await DatabaseHelper.instance.getAllKategori();
    setState(() => _listKategori = data);
  }

  void _clearForm() {
    _namaCtrl.clear();
    setState(() => _editingId = null);
  }

  Future<void> _simpanKategori() async {
    if (_namaCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama kategori wajib diisi!')),
      );
      return;
    }

    final row = {'nama_kategori': _namaCtrl.text.trim()};
    if (_editingId == null) {
      await DatabaseHelper.instance.insertKategori(row);
    } else {
      await DatabaseHelper.instance.updateKategori(_editingId!, row);
    }
    _clearForm();
    _refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _editingId == null
                      ? 'Form Tambah Kategori'
                      : 'Edit Kategori (ID: $_editingId)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kategori',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _simpanKategori,
                        icon: Icon(
                          _editingId == null ? Icons.save : Icons.update,
                        ),
                        label: Text(
                          _editingId == null
                              ? 'Simpan Kategori'
                              : 'Update Kategori',
                        ),
                      ),
                    ),
                    if (_editingId != null) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _clearForm,
                        child: const Text('Batal'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Data Tabel Kategori:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: _listKategori.isEmpty
              ? const Center(child: Text('Belum ada data kategori.'))
              : SingleChildScrollView(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Nama Kategori')),
                      DataColumn(label: Text('Aksi')),
                    ],
                    rows: _listKategori.map((item) {
                      return DataRow(
                        cells: [
                          DataCell(Text(item['id'].toString())),
                          DataCell(Text(item['nama_kategori'])),
                          DataCell(
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _editingId = item['id'];
                                      _namaCtrl.text = item['nama_kategori'];
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () async {
                                    try {
                                      await DatabaseHelper.instance
                                          .deleteKategori(item['id']);
                                      _refreshData();
                                    } catch (e) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Kategori tidak bisa dihapus karena masih dipakai produk.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }
}

// ============================================================================
// 6. HALAMAN TABEL PRODUK (RELASI DENGAN KATEGORI)
// ============================================================================
class ProdukPage extends StatefulWidget {
  final bool isAdmin;
  const ProdukPage({super.key, required this.isAdmin});

  @override
  State<ProdukPage> createState() => _ProdukPageState();
}

class _ProdukPageState extends State<ProdukPage> {
  final _namaCtrl = TextEditingController();
  final _stokCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();

  List _listProduk = [];
  List _listKategori = [];
  int? _selectedKategoriId;
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final produk = await DatabaseHelper.instance.getAllProdukJoin();
    final kategori = await DatabaseHelper.instance.getAllKategori();
    setState(() {
      _listProduk = produk;
      _listKategori = kategori;
    });
  }

  void _clearForm() {
    _namaCtrl.clear();
    _stokCtrl.clear();
    _hargaCtrl.clear();
    setState(() {
      _selectedKategoriId = null;
      _editingId = null;
    });
  }

  Future<void> _simpanProduk() async {
    if (_namaCtrl.text.isEmpty ||
        _selectedKategoriId == null ||
        _stokCtrl.text.isEmpty ||
        _hargaCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field produk wajib diisi!')),
      );
      return;
    }

    final row = {
      'nama_produk': _namaCtrl.text.trim(),
      'id_kategori': _selectedKategoriId,
      'stok': int.tryParse(_stokCtrl.text) ?? 0,
      'harga': int.tryParse(_hargaCtrl.text) ?? 0,
    };

    if (_editingId == null) {
      await DatabaseHelper.instance.insertProduk(row);
    } else {
      await DatabaseHelper.instance.updateProduk(_editingId!, row);
    }

    _clearForm();
    _refreshData();
  }

  void _isiFormEdit(Map<String, dynamic> item) {
    setState(() {
      _editingId = item['id'];
      _namaCtrl.text = item['nama_produk'];
      _selectedKategoriId = item['id_kategori'];
      _stokCtrl.text = item['stok'].toString();
      _hargaCtrl.text = item['harga'].toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Form Input hanya muncul untuk Admin
        if (widget.isAdmin)
          Card(
            margin: const EdgeInsets.all(12),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _editingId == null
                        ? 'Form Tambah Produk'
                        : 'Edit Produk (ID: $_editingId)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _namaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nama Produk',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _selectedKategoriId,
                          isDense: true,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                            border: OutlineInputBorder(),
                          ),
                          items: _listKategori.map((k) {
                            return DropdownMenuItem<int>(
                              value: k['id'],
                              child: Text(
                                k['nama_kategori'],
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() => _selectedKategoriId = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _stokCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stok',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _hargaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga (Rp)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _simpanProduk,
                          icon: Icon(
                            _editingId == null ? Icons.save : Icons.update,
                          ),
                          label: Text(
                            _editingId == null
                                ? 'Simpan Produk'
                                : 'Update Produk',
                          ),
                        ),
                      ),
                      if (_editingId != null) ...[
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _clearForm,
                          child: const Text('Batal'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Data Tabel Produk:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),

        Expanded(
          child: _listProduk.isEmpty
              ? const Center(child: Text('Belum ada data produk.'))
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        const DataColumn(label: Text('ID')),
                        const DataColumn(label: Text('Nama Produk')),
                        const DataColumn(label: Text('Kategori')),
                        const DataColumn(label: Text('Stok')),
                        const DataColumn(label: Text('Harga')),
                        if (widget.isAdmin)
                          const DataColumn(label: Text('Aksi')),
                      ],
                      rows: _listProduk.map((item) {
                        return DataRow(
                          cells: [
                            DataCell(Text(item['id'].toString())),
                            DataCell(Text(item['nama_produk'])),
                            DataCell(Text(item['nama_kategori'])),
                            DataCell(Text(item['stok'].toString())),
                            DataCell(Text('Rp ${item['harga']}')),
                            if (widget.isAdmin)
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      onPressed: () => _isiFormEdit(item),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                      onPressed: () async {
                                        try {
                                          await DatabaseHelper.instance
                                              .deleteProduk(item['id']);
                                          _refreshData();
                                        } catch (e) {
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Produk tidak bisa dihapus karena ada di riwayat transaksi.',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

// ============================================================================
// 7. HALAMAN TABEL PELANGGAN
// ============================================================================
class PelangganPage extends StatefulWidget {
  const PelangganPage({super.key});

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  final _namaCtrl = TextEditingController();
  final _telpCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  List _listPelanggan = [];
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final data = await DatabaseHelper.instance.getAllPelanggan();
    setState(() => _listPelanggan = data);
  }

  void _clearForm() {
    _namaCtrl.clear();
    _telpCtrl.clear();
    _emailCtrl.clear();
    setState(() => _editingId = null);
  }

  Future<void> _simpanPelanggan() async {
    if (_namaCtrl.text.isEmpty ||
        _telpCtrl.text.isEmpty ||
        _emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field pelanggan wajib diisi!')),
      );
      return;
    }

    final row = {
      'nama_pelanggan': _namaCtrl.text.trim(),
      'no_telp': _telpCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
    };

    if (_editingId == null) {
      await DatabaseHelper.instance.insertPelanggan(row);
    } else {
      await DatabaseHelper.instance.updatePelanggan(_editingId!, row);
    }

    _clearForm();
    _refreshData();
  }

  void _isiFormEdit(Map<String, dynamic> item) {
    setState(() {
      _editingId = item['id'];
      _namaCtrl.text = item['nama_pelanggan'];
      _telpCtrl.text = item['no_telp'];
      _emailCtrl.text = item['email'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _editingId == null
                      ? 'Form Tambah Pelanggan'
                      : 'Edit Pelanggan (ID: $_editingId)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pelanggan',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _telpCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'No. Telp',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _simpanPelanggan,
                        icon: Icon(
                          _editingId == null ? Icons.save : Icons.update,
                        ),
                        label: Text(
                          _editingId == null
                              ? 'Simpan Pelanggan'
                              : 'Update Pelanggan',
                        ),
                      ),
                    ),
                    if (_editingId != null) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _clearForm,
                        child: const Text('Batal'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Data Tabel Pelanggan:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: _listPelanggan.isEmpty
              ? const Center(child: Text('Belum ada data pelanggan.'))
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('Nama Pelanggan')),
                        DataColumn(label: Text('No. Telp')),
                        DataColumn(label: Text('Email')),
                        DataColumn(label: Text('Aksi')),
                      ],
                      rows: _listPelanggan.map((item) {
                        return DataRow(
                          cells: [
                            DataCell(Text(item['id'].toString())),
                            DataCell(Text(item['nama_pelanggan'])),
                            DataCell(Text(item['no_telp'])),
                            DataCell(Text(item['email'])),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                      size: 20,
                                    ),
                                    onPressed: () => _isiFormEdit(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                      size: 20,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await DatabaseHelper.instance
                                            .deletePelanggan(item['id']);
                                        _refreshData();
                                      } catch (e) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Pelanggan tidak bisa dihapus karena memiliki riwayat transaksi.',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

// ============================================================================
// 8. HALAMAN TRANSAKSI & DETAIL TRANSAKSI (MULTI-ITEM KERANJANG + ID KASIR)
// ============================================================================
class TransaksiPage extends StatefulWidget {
  final Map<String, dynamic> currentUser;

  const TransaksiPage({super.key, required this.currentUser});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  List _listProduk = [];
  List _listPelanggan = [];
  List _listTransaksi = [];

  // Keranjang sementara untuk detail_transaksi
  final List _keranjang = [];

  int? _selectedProdukId;
  int? _selectedPelangganId;
  final _jumlahCtrl = TextEditingController(text: '1');
  final _tanggalCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tanggalCtrl.text = DateTime.now().toIso8601String().split('T')[0];
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final produk = await DatabaseHelper.instance.getAllProdukJoin();
    final pelanggan = await DatabaseHelper.instance.getAllPelanggan();
    final transaksi = await DatabaseHelper.instance.getAllTransaksiJoin();

    setState(() {
      _listProduk = produk;
      _listPelanggan = pelanggan;
      _listTransaksi = transaksi;
    });
  }

  int get _grandTotal {
    int total = 0;
    for (final item in _keranjang) {
      total += (item['harga_satuan'] as int) * (item['jumlah_beli'] as int);
    }
    return total;
  }

  void _tambahKeKeranjang() {
    final qty = int.tryParse(_jumlahCtrl.text) ?? 0;
    if (_selectedProdukId == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih produk dan masukkan jumlah > 0!')),
      );
      return;
    }

    final produk = _listProduk.firstWhere((p) => p['id'] == _selectedProdukId);
    final stokTersedia = produk['stok'] as int;

    // Cek apakah produk sudah ada di keranjang
    final existingIdx = _keranjang.indexWhere(
      (item) => item['id_produk'] == _selectedProdukId,
    );
    final qtySudahDiKeranjang = existingIdx != -1
        ? (_keranjang[existingIdx]['jumlah_beli'] as int)
        : 0;

    if (qty + qtySudahDiKeranjang > stokTersedia) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stok tidak mencukupi! Sisa stok: $stokTersedia'),
        ),
      );
      return;
    }

    setState(() {
      if (existingIdx != -1) {
        _keranjang[existingIdx]['jumlah_beli'] += qty;
      } else {
        _keranjang.add({
          'id_produk': produk['id'],
          'nama_produk': produk['nama_produk'],
          'harga_satuan': produk['harga'],
          'jumlah_beli': qty,
        });
      }
      _selectedProdukId = null;
      _jumlahCtrl.text = '1';
    });
  }

  Future<void> _simpanTransaksi() async {
    if (_selectedPelangganId == null ||
        _keranjang.isEmpty ||
        _tanggalCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih pelanggan dan tambahkan minimal 1 item produk!'),
        ),
      );
      return;
    }

    await DatabaseHelper.instance.insertTransaksiLengkap(
      idPelanggan: _selectedPelangganId!,
      idKasir: widget.currentUser['id'] as int,
      tanggal: _tanggalCtrl.text,
      items: List.from(_keranjang),
    );

    setState(() {
      _keranjang.clear();
      _selectedPelangganId = null;
      _selectedProdukId = null;
    });

    _loadAllData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi berhasil disimpan!')),
    );
  }

  Future<void> _lihatDetailDialog(Map<String, dynamic> transaksi) async {
    final details = await DatabaseHelper.instance.getDetailTransaksi(
      transaksi['id'],
    );
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Detail Nota #${transaksi['id']}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tanggal: ${transaksi['tanggal_transaksi']}'),
              Text('Pelanggan: ${transaksi['nama_pelanggan']}'),
              Text('Kasir: ${transaksi['nama_kasir']}'),
              const Divider(),
              ...details.map((d) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${d['nama_produk']} (${d['jumlah_beli']} x Rp ${d['harga_satuan']})',
                        ),
                      ),
                      Text(
                        'Rp ${d['subtotal']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Total: Rp ${transaksi['total_bayar']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.indigo,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- FORM TRANSAKSI & KERANJANG ---
          Card(
            margin: const EdgeInsets.all(12),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Form Transaksi (Kasir: ${widget.currentUser['nama_user']})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<int>(
                          value: _selectedPelangganId,
                          isDense: true,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Pelanggan',
                            border: OutlineInputBorder(),
                          ),
                          items: _listPelanggan.map((item) {
                            return DropdownMenuItem<int>(
                              value: item['id'],
                              child: Text(
                                item['nama_pelanggan'],
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => _selectedPelangganId = val),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _tanggalCtrl,
                          readOnly: true,
                          onTap: () async {
                            DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() {
                                _tanggalCtrl.text =
                                    picked.toIso8601String().split('T')[0];
                              });
                            }
                          },
                          decoration: const InputDecoration(
                            labelText: 'Tanggal',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Baris Tambah Item ke Keranjang
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<int>(
                          value: _selectedProdukId,
                          isDense: true,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Pilih Produk',
                            border: OutlineInputBorder(),
                          ),
                          items: _listProduk.map((item) {
                            return DropdownMenuItem<int>(
                              value: item['id'],
                              child: Text(
                                '${item['nama_produk']} (Stok: ${item['stok']})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => _selectedProdukId = val),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: _jumlahCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Qty',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        tooltip: 'Tambah ke Keranjang',
                        onPressed: _tambahKeKeranjang,
                        icon: const Icon(Icons.add_shopping_cart),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Daftar Item di Keranjang (Calon detail_transaksi)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.indigo.shade100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Keranjang Belanja:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (_keranjang.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              'Belum ada item dipilih.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        else
                          ..._keranjang.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final item = entry.value;
                            final sub =
                                item['harga_satuan'] * item['jumlah_beli'];
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item['nama_produk']} (${item['jumlah_beli']}x)',
                                  ),
                                ),
                                Text('Rp $sub'),
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    size: 18,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() => _keranjang.removeAt(idx));
                                  },
                                ),
                              ],
                            );
                          }),
                        const Divider(),
                        Text(
                          'Total Bayar: Rp $_grandTotal',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.indigo,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _simpanTransaksi,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Simpan Transaksi'),
                  ),
                ],
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Text(
              'Riwayat Transaksi:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          // --- TABEL RIWAYAT TRANSAKSI ---
          _listTransaksi.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Belum ada data transaksi.')),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Tanggal')),
                      DataColumn(label: Text('Pelanggan')),
                      DataColumn(label: Text('Kasir')),
                      DataColumn(label: Text('Item')),
                      DataColumn(label: Text('Total')),
                      DataColumn(label: Text('Aksi')),
                    ],
                    rows: _listTransaksi.map((item) {
                      return DataRow(
                        cells: [
                          DataCell(Text('#${item['id']}')),
                          DataCell(Text(item['tanggal_transaksi'])),
                          DataCell(Text(item['nama_pelanggan'])),
                          DataCell(Text(item['nama_kasir'])),
                          DataCell(Text('${item['total_item']} pcs')),
                          DataCell(Text('Rp ${item['total_bayar']}')),
                          DataCell(
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'Lihat Detail Item',
                                  icon: const Icon(
                                    Icons.receipt,
                                    color: Colors.indigo,
                                    size: 20,
                                  ),
                                  onPressed: () => _lihatDetailDialog(item),
                                ),
                                IconButton(
                                  tooltip: 'Hapus Transaksi',
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () async {
                                    await DatabaseHelper.instance
                                        .deleteTransaksi(item['id']);
                                    _loadAllData();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ],
      ),
    );
  }
}