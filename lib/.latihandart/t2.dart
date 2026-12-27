void main() {
  int hargaBarang = 150000;
  int jumlahBeli = 3;
  double diskonPersen = 0.25;
  int totalHarga = hargaBarang * jumlahBeli;
  double totalSetelahDiskon = totalHarga - (totalHarga * diskonPersen);
  print('Total sebelum diskon: Rp$totalHarga');
  print('Total setelah diskon: Rp${totalSetelahDiskon.toStringAsFixed(0)}');
}
