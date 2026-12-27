import 'package:flutter/material.dart';
import '../database/database_helper.dart';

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

    final Map<String, dynamic> row = {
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