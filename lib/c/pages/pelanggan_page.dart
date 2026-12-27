import 'package:flutter/material.dart';
import '../database/database_helper.dart';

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