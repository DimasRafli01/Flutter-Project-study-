import 'package:flutter/material.dart';
import '../database/database_helper.dart';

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
                            final now = DateTime.now();
                            // Normalisasi ke jam 00:00:00 agar hari ini tetap bisa dipilih tanpa error
                            final today = DateTime(
                              now.year,
                              now.month,
                              now.day,
                            );

                            DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: today,
                              firstDate: today, // <-- Ubah dari DateTime(2020) menjadi today
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() {
                                _tanggalCtrl.text = picked
                                    .toIso8601String()
                                    .split('T')[0];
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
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
