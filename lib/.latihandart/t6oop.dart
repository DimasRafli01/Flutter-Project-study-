abstract class Kendaraan {
  void bunyiKlakson();
}

class Motor extends Kendaraan {
  @override
  void bunyiKlakson() {
    print("Motor: Tin tin!");
  }
}

class Mobil extends Kendaraan {
  @override
  void bunyiKlakson() {
    print("Mobil: Biiip biiip!");
  }
}

void main() {
  List<Kendaraan> daftarKendaraan = [
    Motor(),
    Mobil(),
    Motor(),
    Mobil(),
  ];

  print("Suara Klakson");
  for (var kendaraan in daftarKendaraan) {
    kendaraan.bunyiKlakson();
  }
}