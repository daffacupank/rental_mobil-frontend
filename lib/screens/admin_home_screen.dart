import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:image_picker/image_picker.dart';
import '../models/car.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  _AdminHomeScreenState createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _merekController = TextEditingController();
  final _modelController = TextEditingController();
  final _tahunController = TextEditingController();
  final _hargaSewaController = TextEditingController();
  final _deskripsiController = TextEditingController();

  // Mendefinisikan warna kustom
  static const Color aquaColor = Color.fromRGBO(0, 255, 255, 1.0);
  static const Color darkBlueColor = Color.fromRGBO(0, 0, 139, 1.0);

  String? _successMessage;
  String? _errorMessage;
  Uint8List? _gambarBytes;
  String? _gambarName;
  File? _gambarFile;
  bool _isEdit = false;
  int? _editCarId;
  bool _isLoading = false;
  late Future<List<Car>> _cars;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refreshCarList();
  }

  @override
  void dispose() {
    _merekController.dispose();
    _modelController.dispose();
    _tahunController.dispose();
    _hargaSewaController.dispose();
    _deskripsiController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _refreshCarList() {
    setState(() {
      _cars = apiService.getCars();
    });
  }

  void _pickImage() async {
    try {
      if (kIsWeb) {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.image,
        );
        if (result != null && result.files.single.bytes != null) {
          setState(() {
            _gambarBytes = result.files.single.bytes;
            _gambarName = result.files.single.name;
          });
        }
      } else {
        final picked = await ImagePicker().pickImage(
          source: ImageSource.gallery,
        );
        if (picked != null) {
          setState(() {
            _gambarFile = File(picked.path);
          });
        }
      }
    } catch (e) {
      _showErrorMessage('Error saat memilih gambar: ${e.toString()}');
    }
  }

  void _resetForm() {
    _merekController.clear();
    _modelController.clear();
    _tahunController.clear();
    _hargaSewaController.clear();
    _deskripsiController.clear();
    setState(() {
      _gambarFile = null;
      _gambarBytes = null;
      _gambarName = null;
      _isEdit = false;
      _editCarId = null;
      _errorMessage = null;
      _successMessage = null;
    });
  }

  void _showSuccessMessage(String message) {
    setState(() {
      _successMessage = message;
      _errorMessage = null;
    });
    // Auto-hide success message after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _successMessage = null;
        });
      }
    });
  }

  void _showErrorMessage(String message) {
    setState(() {
      _errorMessage = message;
      _successMessage = null;
    });
  }

  Future<void> _addOrEditCar() async {
    if (_formKey.currentState!.validate()) {
      if ((kIsWeb && _gambarBytes == null && !_isEdit) ||
          (!kIsWeb && _gambarFile == null && !_isEdit)) {
        _showErrorMessage('Silakan pilih gambar mobil');
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        if (_isEdit && _editCarId != null) {
          if (kIsWeb) {
            await apiService.editCarWeb(
              carId: _editCarId!,
              merek: _merekController.text,
              model: _modelController.text,
              tahun: int.parse(_tahunController.text),
              hargaSewa: double.parse(_hargaSewaController.text),
              deskripsi: _deskripsiController.text,
              gambarBytes: _gambarBytes,
              gambarName: _gambarName,
            );
          } else {
            await apiService.editCar(
              _editCarId!,
              _merekController.text,
              _modelController.text,
              int.parse(_tahunController.text),
              double.parse(_hargaSewaController.text),
              _deskripsiController.text,
              gambarFile: _gambarFile,
            );
          }
          _showSuccessMessage('Mobil berhasil diperbarui!');
        } else {
          if (kIsWeb) {
            await apiService.addCarWeb(
              merek: _merekController.text,
              model: _modelController.text,
              tahun: int.parse(_tahunController.text),
              hargaSewa: double.parse(_hargaSewaController.text),
              deskripsi: _deskripsiController.text,
              gambarBytes: _gambarBytes!,
              gambarName: _gambarName!,
            );
          } else {
            await apiService.addCar(
              _merekController.text,
              _modelController.text,
              int.parse(_tahunController.text),
              double.parse(_hargaSewaController.text),
              _deskripsiController.text,
              gambarFile: _gambarFile!,
            );
          }
          _showSuccessMessage('Mobil berhasil ditambahkan!');
        }
        _resetForm();
        _refreshCarList();
      } catch (e) {
        _showErrorMessage('Error: ${e.toString()}');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _confirmDeleteCar(Car car) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text(
            'Apakah Anda yakin ingin menghapus ${car.merek} ${car.model}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(foregroundColor: aquaColor),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteCar(car.id);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteCar(int carId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await apiService.deleteCar(carId);
      _showSuccessMessage('Mobil berhasil dihapus!');
      _refreshCarList();
    } catch (e) {
      _showErrorMessage('Error saat menghapus mobil: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: darkBlueColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: aquaColor,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'Daftar Mobil'),
            Tab(icon: Icon(Icons.add), text: 'Tambah/Edit Mobil'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab Daftar Mobil
          FutureBuilder<List<Car>>(
            future: _cars,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: darkBlueColor),
                );
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('Tidak ada mobil tersedia'));
              }

              return ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final car = snapshot.data![index];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(16),
                      leading:
                          car.gambar != null && car.gambar!.isNotEmpty
                              ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  car.gambar!.startsWith('http')
                                      ? car.gambar!
                                      : 'http://192.168.1.6:3000${car.gambar}',
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) => Icon(
                                        Icons.image_not_supported,
                                        color: Colors.grey[400],
                                      ),
                                ),
                              )
                              : Icon(
                                Icons.directions_car,
                                color: darkBlueColor,
                              ),
                      title: Text(
                        '${car.merek} ${car.model}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: darkBlueColor,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4),
                          Text('Tahun: ${car.tahun}'),
                          Text(
                            'Harga Sewa: Rp ${car.hargaSewa.toStringAsFixed(2)}/hari',
                            style: TextStyle(
                              color: aquaColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: darkBlueColor),
                            onPressed: () {
                              _merekController.text = car.merek;
                              _modelController.text = car.model;
                              _tahunController.text = car.tahun.toString();
                              _hargaSewaController.text =
                                  car.hargaSewa.toString();
                              _deskripsiController.text = car.deskripsi ?? '';
                              setState(() {
                                _isEdit = true;
                                _editCarId = car.id;
                              });
                              _tabController.animateTo(1);
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDeleteCar(car),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          // Tab Tambah/Edit Mobil
          SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_successMessage != null)
                    Container(
                      padding: EdgeInsets.all(12),
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green.shade700,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _successMessage!,
                              style: TextStyle(color: Colors.green.shade700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_errorMessage != null)
                    Container(
                      padding: EdgeInsets.all(12),
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error, color: Colors.red.shade700),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _merekController,
                            decoration: InputDecoration(
                              labelText: 'Merek',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(
                                Icons.directions_car,
                                color: darkBlueColor,
                              ),
                              labelStyle: TextStyle(color: darkBlueColor),
                            ),
                            validator:
                                (value) =>
                                    value!.isEmpty
                                        ? 'Masukkan merek mobil'
                                        : null,
                          ),
                          SizedBox(height: 16),
                          TextFormField(
                            controller: _modelController,
                            decoration: InputDecoration(
                              labelText: 'Model',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(
                                Icons.car_rental,
                                color: darkBlueColor,
                              ),
                              labelStyle: TextStyle(color: darkBlueColor),
                            ),
                            validator:
                                (value) =>
                                    value!.isEmpty
                                        ? 'Masukkan model mobil'
                                        : null,
                          ),
                          SizedBox(height: 16),
                          TextFormField(
                            controller: _tahunController,
                            decoration: InputDecoration(
                              labelText: 'Tahun',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(
                                Icons.calendar_today,
                                color: darkBlueColor,
                              ),
                              labelStyle: TextStyle(color: darkBlueColor),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value!.isEmpty) return 'Masukkan tahun mobil';
                              if (int.tryParse(value) == null) {
                                return 'Masukkan angka yang valid';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16),
                          TextFormField(
                            controller: _hargaSewaController,
                            decoration: InputDecoration(
                              labelText: 'Harga Sewa per Hari',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(
                                Icons.attach_money,
                                color: darkBlueColor,
                              ),
                              labelStyle: TextStyle(color: darkBlueColor),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Masukkan harga sewa';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Masukkan angka yang valid';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16),
                          TextFormField(
                            controller: _deskripsiController,
                            decoration: InputDecoration(
                              labelText: 'Deskripsi',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(
                                Icons.description,
                                color: darkBlueColor,
                              ),
                              labelStyle: TextStyle(color: darkBlueColor),
                            ),
                            maxLines: 3,
                          ),
                          SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _pickImage,
                            icon: Icon(Icons.image),
                            label: Text(
                              _gambarFile != null || _gambarBytes != null
                                  ? 'Ganti Gambar'
                                  : 'Pilih Gambar',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkBlueColor,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                          if (_gambarFile != null || _gambarBytes != null)
                            Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: Text(
                                'Gambar dipilih: ${_gambarName ?? _gambarFile!.path.split('/').last}',
                                style: TextStyle(color: darkBlueColor),
                              ),
                            ),
                          SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _isLoading ? null : _addOrEditCar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: darkBlueColor,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child:
                                _isLoading
                                    ? CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                    : Text(
                                      _isEdit ? 'Update Mobil' : 'Tambah Mobil',
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
