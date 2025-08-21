import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/car.dart';
import '../models/order.dart';
import 'dart:io';

class ApiService {
  final String baseUrl = 'http://192.168.1.6:3000/api';
  final storage = const FlutterSecureStorage();

  Future<void> register(
    String nama,
    String email,
    String password,
    String noTelepon,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama,
        'email': email,
        'password': password,
        'no_telepon': noTelepon,
      }),
    );
    if (response.statusCode != 201) throw Exception('Registrasi gagal');
  }

  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await storage.write(key: 'token', value: data['token']);
      await storage.write(key: 'role', value: 'user');
      return data['token'];
    } else {
      throw Exception('Login gagal');
    }
  }

  Future<String> adminLogin(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await storage.write(key: 'token', value: data['token']);
      await storage.write(key: 'role', value: 'admin');
      return data['token'];
    } else {
      throw Exception('Login admin gagal');
    }
  }

  Future<List<Car>> getCars() async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/users/cars'),
      headers: token != null ? {'Authorization': 'Bearer $token'} : {},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Car.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat mobil');
    }
  }

  Future<void> createOrder(
    int carId,
    String tanggalSewa,
    String tanggalPengembalian,
  ) async {
    final token = await storage.read(key: 'token');
    final response = await http.post(
      Uri.parse('$baseUrl/users/orders'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'car_id': carId,
        'tanggal_sewa': tanggalSewa,
        'tanggal_pengembalian': tanggalPengembalian,
      }),
    );
    if (response.statusCode != 201) throw Exception('Gagal membuat pesanan');
  }

  Future<List<Order>> getOrderHistory() async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/users/orders'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Order.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat riwayat pesanan');
    }
  }

  Future<List<Order>> getAllOrders() async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/admin/orders'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Order.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat semua pesanan');
    }
  }

  Future<void> addCar(
    String merek,
    String model,
    int tahun,
    double hargaSewa,
    String deskripsi, {
    File? gambarFile,
  }) async {
    final token = await storage.read(key: 'token');
    var uri = Uri.parse('$baseUrl/admin/cars');
    var request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['merek'] = merek;
    request.fields['model'] = model;
    request.fields['tahun'] = tahun.toString();
    request.fields['harga_sewa'] = hargaSewa.toString();
    request.fields['deskripsi'] = deskripsi;
    if (gambarFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', gambarFile.path),
      );
    }
    var response = await request.send();
    if (response.statusCode != 201) {
      throw Exception('Gagal menambahkan mobil');
    }
  }

  Future<void> editCar(
    int carId,
    String merek,
    String model,
    int tahun,
    double hargaSewa,
    String deskripsi, {
    File? gambarFile,
  }) async {
    final token = await storage.read(key: 'token');
    var uri = Uri.parse('$baseUrl/admin/cars/$carId');
    var request = http.MultipartRequest('PUT', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['merek'] = merek;
    request.fields['model'] = model;
    request.fields['tahun'] = tahun.toString();
    request.fields['harga_sewa'] = hargaSewa.toString();
    request.fields['deskripsi'] = deskripsi;
    if (gambarFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', gambarFile.path),
      );
    }
    var response = await request.send();
    if (response.statusCode != 200) {
      throw Exception('Gagal mengedit mobil');
    }
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    final token = await storage.read(key: 'token');
    final response = await http.put(
      Uri.parse('$baseUrl/admin/orders/$orderId/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal memperbarui status pesanan');
    }
  }

  Future<void> logout() async {
    await storage.delete(key: 'token');
    await storage.delete(key: 'role');
  }

  Future<void> addCarWeb({
    required String merek,
    required String model,
    required int tahun,
    required double hargaSewa,
    required String deskripsi,
    Uint8List? gambarBytes,
    String? gambarName,
  }) async {
    final token = await storage.read(key: 'token');
    var uri = Uri.parse('$baseUrl/admin/cars');
    var request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['merek'] = merek;
    request.fields['model'] = model;
    request.fields['tahun'] = tahun.toString();
    request.fields['harga_sewa'] = hargaSewa.toString();
    request.fields['deskripsi'] = deskripsi;
    if (gambarBytes != null && gambarName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          gambarBytes,
          filename: gambarName,
        ),
      );
    }
    var response = await request.send();
    if (response.statusCode != 201) {
      throw Exception('Gagal menambahkan mobil');
    }
  }

  Future<void> editCarWeb({
    required int carId,
    required String merek,
    required String model,
    required int tahun,
    required double hargaSewa,
    required String deskripsi,
    Uint8List? gambarBytes,
    String? gambarName,
  }) async {
    final token = await storage.read(key: 'token');
    var uri = Uri.parse('$baseUrl/admin/cars/$carId');
    var request = http.MultipartRequest('PUT', uri);
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['merek'] = merek;
    request.fields['model'] = model;
    request.fields['tahun'] = tahun.toString();
    request.fields['harga_sewa'] = hargaSewa.toString();
    request.fields['deskripsi'] = deskripsi;
    if (gambarBytes != null && gambarName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          gambarBytes,
          filename: gambarName,
        ),
      );
    }
    var response = await request.send();
    if (response.statusCode != 200) {
      throw Exception('Gagal mengedit mobil');
    }
  }

  Future<void> deleteCar(int carId) async {
    final token = await storage.read(key: 'token');
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/cars/$carId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus mobil');
    }
  }
}

final apiService = ApiService();
