class Kendaraan {
  int? id;
  String nama;
  String merk;
  String plat;
  int tahun;

  Kendaraan({
    this.id,
    required this.nama,
    required this.merk,
    required this.plat,
    required this.tahun,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'merk': merk,
      'plat': plat,
      'tahun': tahun,
    };
  }

  factory Kendaraan.fromMap(Map<String, dynamic> map) {
    return Kendaraan(
      id: map['id'],
      nama: map['nama'],
      merk: map['merk'],
      plat: map['plat'],
      tahun: map['tahun'],
    );
  }
}