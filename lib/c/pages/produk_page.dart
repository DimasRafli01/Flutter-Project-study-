import 'package:flutter/material.dart';
import '../database/database_helper.dart';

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