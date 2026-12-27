void main() {
  List<Map<String, dynamic>> daftarBuah = [
    {'nama': 'Apel', 'harga': 15000},
    {'nama': 'Pisang', 'harga': 8000},
    {'nama': 'Jeruk', 'harga': 12000},
    {'nama': 'Mangga', 'harga': 18000},
    {'nama': 'Salak', 'harga': 7000},
  ];

  var buahMahal = daftarBuah.where((buah) => buah['harga'] > 10000);

  print("Buah harga di atas Rp10.000");
  for (var buah in buahMahal) {
    print("${buah['nama']} - Rp${buah['harga']}");
  }


  var namaKapital = daftarBuah.map((buah) => buah['nama'].toString().toUpperCase());

  print("Semua nama buah");
  print(namaKapital);
}