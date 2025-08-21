class Order {
  final int id;
  final int userId;
  final int carId;
  final String tanggalSewa;
  final String tanggalPengembalian;
  final String status;
  final double totalHarga;
  final String? merek;
  final String? model;

  Order({
    required this.id,
    required this.userId,
    required this.carId,
    required this.tanggalSewa,
    required this.tanggalPengembalian,
    required this.status,
    required this.totalHarga,
    this.merek,
    this.model,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['order_id'],
      userId: json['user_id'],
      carId: json['car_id'],
      tanggalSewa: json['tanggal_sewa'],
      tanggalPengembalian: json['tanggal_pengembalian'],
      status: json['status'],
      totalHarga: double.parse(json['total_harga'].toString()),
      merek: json['merek'],
      model: json['model'],
    );
  }
}
