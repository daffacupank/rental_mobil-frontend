import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/car.dart';
import '../services/api_service.dart';
import 'order_history_screen.dart';

class OrderScreen extends StatefulWidget {
  final Car car;

  const OrderScreen({super.key, required this.car});

  @override
  _OrderScreenState createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _tanggalSewa;
  DateTime? _tanggalPengembalian;
  String? _errorMessage;
  String? _successMessage;
  bool _isLoading = false;
  final _currencyFormat = NumberFormat.currency(
    locale: 'id',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Mendefinisikan warna kustom
  static const Color aquaColor = Color.fromRGBO(0, 255, 255, 1.0);
  static const Color darkBlueColor = Color.fromRGBO(0, 0, 139, 1.0);

  int get _durationDays {
    if (_tanggalSewa == null || _tanggalPengembalian == null) return 0;
    return _tanggalPengembalian!.difference(_tanggalSewa!).inDays + 1;
  }

  double get _totalHarga {
    return _durationDays * widget.car.hargaSewa;
  }

  Future<void> _selectDate(BuildContext context, bool isSewa) async {
    final DateTime initialDate =
        isSewa
            ? _tanggalSewa ?? DateTime.now()
            : _tanggalPengembalian ??
                (_tanggalSewa != null
                    ? _tanggalSewa!.add(const Duration(days: 1))
                    : DateTime.now().add(const Duration(days: 1)));

    final DateTime firstDate =
        isSewa ? DateTime.now() : _tanggalSewa ?? DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: darkBlueColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isSewa) {
          _tanggalSewa = picked;
          // If return date is before new rental date, reset it
          if (_tanggalPengembalian != null &&
              _tanggalPengembalian!.isBefore(_tanggalSewa!)) {
            _tanggalPengembalian = null;
          }
        } else {
          _tanggalPengembalian = picked;
        }
        _errorMessage = null;
      });
    }
  }

  void _submitOrder() async {
    if (_formKey.currentState!.validate()) {
      if (_tanggalSewa == null) {
        setState(() {
          _errorMessage = 'Silakan pilih tanggal sewa';
        });
        return;
      }

      if (_tanggalPengembalian == null) {
        setState(() {
          _errorMessage = 'Silakan pilih tanggal pengembalian';
        });
        return;
      }

      if (_tanggalPengembalian!.isBefore(_tanggalSewa!)) {
        setState(() {
          _errorMessage = 'Tanggal pengembalian harus setelah tanggal sewa';
        });
        return;
      }

      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      try {
        await apiService.createOrder(
          widget.car.id,
          DateFormat('yyyy-MM-dd').format(_tanggalSewa!),
          DateFormat('yyyy-MM-dd').format(_tanggalPengembalian!),
        );

        setState(() {
          _successMessage = 'Pesanan berhasil dibuat!';
          _isLoading = false;
        });

        // Show success message before navigating
        await Future.delayed(const Duration(seconds: 1));

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => OrderHistoryScreen()),
        );
      } catch (e) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = widget.car.gambar;
    final baseUrl = 'http://192.168.1.6:3000';
    final String? fullImageUrl =
        imageUrl != null && imageUrl.isNotEmpty
            ? (imageUrl.startsWith('http') ? imageUrl : baseUrl + imageUrl)
            : null;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Pesan Mobil'),
        backgroundColor: darkBlueColor,
        elevation: 0,
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator(color: darkBlueColor))
              : SingleChildScrollView(
                child: Column(
                  children: [
                    // Car image and basic info
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(color: Colors.grey.shade200),
                      child:
                          fullImageUrl != null
                              ? Image.network(
                                fullImageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 64,
                                      color: Colors.grey,
                                    ),
                                  );
                                },
                              )
                              : const Center(
                                child: Icon(
                                  Icons.directions_car,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                              ),
                    ),

                    // Car details
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: darkBlueColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.car.merek} ${widget.car.model}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tahun ${widget.car.tahun}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${_currencyFormat.format(widget.car.hargaSewa)}/hari',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: darkBlueColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Order form
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_errorMessage != null)
                              Container(
                                padding: const EdgeInsets.all(8),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.red.shade700,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (_successMessage != null)
                              Container(
                                padding: const EdgeInsets.all(8),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.green.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline,
                                      color: Colors.green.shade700,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _successMessage!,
                                        style: TextStyle(
                                          color: Colors.green.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Text(
                              'Pilih Tanggal',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: darkBlueColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _selectDate(context, true),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Tanggal Sewa',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.calendar_today,
                                          color: darkBlueColor,
                                        ),
                                      ),
                                      child: Text(
                                        _tanggalSewa != null
                                            ? DateFormat(
                                              'dd MMMM yyyy',
                                            ).format(_tanggalSewa!)
                                            : 'Pilih tanggal',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _selectDate(context, false),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Tanggal Kembali',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          Icons.calendar_today,
                                          color: darkBlueColor,
                                        ),
                                      ),
                                      child: Text(
                                        _tanggalPengembalian != null
                                            ? DateFormat(
                                              'dd MMMM yyyy',
                                            ).format(_tanggalPengembalian!)
                                            : 'Pilih tanggal',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ringkasan Biaya',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: darkBlueColor,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Durasi Sewa',
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      Text(
                                        '$_durationDays hari',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: darkBlueColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Harga per Hari',
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      Text(
                                        _currencyFormat.format(
                                          widget.car.hargaSewa,
                                        ),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: darkBlueColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 24),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Total',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: darkBlueColor,
                                        ),
                                      ),
                                      Text(
                                        _currencyFormat.format(_totalHarga),
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: aquaColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _submitOrder,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: darkBlueColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child:
                                    _isLoading
                                        ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                        : const Text(
                                          'Pesan Sekarang',
                                          style: TextStyle(fontSize: 16),
                                        ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
