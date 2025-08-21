class Car {
  final int id;
  final String merek;
  final String model;
  final int tahun;
  final double hargaSewa;
  final String status;
  final String? deskripsi;
  final String? gambar;

  Car({
    required this.id,
    required this.merek,
    required this.model,
    required this.tahun,
    required this.hargaSewa,
    required this.status,
    this.deskripsi,
    this.gambar,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['car_id'],
      merek: json['merek'],
      model: json['model'],
      tahun: json['tahun'],
      hargaSewa: double.parse(json['harga_sewa'].toString()),
      status: json['status'],
      deskripsi: json['deskripsi'],
      gambar: json['gambar'],
    );
  }
}
