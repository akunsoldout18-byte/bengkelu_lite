class Servis {
  int? id;
  int kendaraanId;
  String jenisServis;
  String tanggal;
  int biaya;

  Servis({
    this.id,
    required this.kendaraanId,
    required this.jenisServis,
    required this.tanggal,
    required this.biaya,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kendaraan_id': kendaraanId,
      'jenis_servis': jenisServis,
      'tanggal': tanggal,
      'biaya': biaya,
    };
  }

  factory Servis.fromMap(Map<String, dynamic> map) {
    return Servis(
      id: map['id'],
      kendaraanId: map['kendaraan_id'],
      jenisServis: map['jenis_servis'],
      tanggal: map['tanggal'],
      biaya: map['biaya'],
    );
  }
}