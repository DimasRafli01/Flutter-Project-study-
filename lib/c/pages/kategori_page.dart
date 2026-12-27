import 'package:flutter/material.dart';
import '../database/database_helper.dart';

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