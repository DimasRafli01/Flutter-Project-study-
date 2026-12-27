import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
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

    await db.execute('''
      CREATE TABLE kategori (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_kategori TEXT NOT NULL
      )
    ''');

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

    await db.execute('''
      CREATE TABLE pelanggan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pelanggan TEXT NOT NULL,
        no_telp TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');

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

    // Seeding Data Awal
    await db.execute('''
      INSERT INTO user (nama_user, password, email, no_telp, role) VALUES 
      ('Administrator', '123', 'admin@toko.com', '081200000001', 1),
      ('Budi Kasir', '123', 'kasir@toko.com', '081200000002', 0)
    ''');

    await db.execute('''
      INSERT INTO kategori (nama_kategori) VALUES 
      ('Charger'),
      ('Audio'),
      ('Casing'),
      ('Pelindung Layar')
    ''');

    await db.execute('''
      INSERT INTO produk (nama_produk, id_kategori, stok, harga) VALUES 
      ('Charger Fast Charging 20W', 1, 15, 75000),
      ('Earphone Type C', 2, 10, 55000),
      ('Softcase Bening Anti Crack', 3, 30, 25000),
      ('Tempered Glass Full Cover', 4, 25, 35000)
    ''');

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
    row['role'] = 0;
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

  // --- CRUD PRODUK ---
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

  // --- CRUD TRANSAKSI ---
  Future<void> insertTransaksiLengkap({
    required int idPelanggan,
    required int idKasir,
    required String tanggal,
    required List items,
  }) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      final idTransaksi = await txn.insert('transaksi', {
        'id_pelanggan': idPelanggan,
        'id_kasir': idKasir,
        'tanggal_transaksi': tanggal,
      });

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
      await txn.delete('transaksi', where: 'id = ?', whereArgs: [idTransaksi]);
    });
  }
}