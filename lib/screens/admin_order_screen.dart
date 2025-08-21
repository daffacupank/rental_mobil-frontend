import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/order.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  _AdminOrderScreenState createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  late Future<List<Order>> _orders;
  final Map<int, String?> _selectedStatus = {};

  // Mendefinisikan warna kustom
  static const Color aquaColor = Color.fromRGBO(0, 255, 255, 1.0);
  static const Color darkBlueColor = Color.fromRGBO(0, 0, 139, 1.0);

  @override
  void initState() {
    super.initState();
    _orders = apiService.getAllOrders();
  }

  void _updateStatus(int orderId, String? newStatus) async {
    if (newStatus != null) {
      try {
        await apiService.updateOrderStatus(orderId, newStatus);
        setState(() {
          _orders = apiService.getAllOrders(); // Refresh list
          _selectedStatus[orderId] = null;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: darkBlueColor),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Kelola Pesanan'),
        backgroundColor: darkBlueColor,
        elevation: 0,
      ),
      body: FutureBuilder<List<Order>>(
        future: _orders,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: darkBlueColor),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Tidak ada pesanan'));
          }
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final order = snapshot.data![index];
              final currentStatus = order.status;
              final statusList =
                  [
                    'pending',
                    'disewa',
                    'selesai',
                  ].where((s) => s != currentStatus).toList();
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.merek ?? '-'} ${order.model ?? ''}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: darkBlueColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Status saat ini: ${order.status}',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Total: Rp ${order.totalHarga.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: aquaColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButton<String>(
                              value: _selectedStatus[order.id] ?? currentStatus,
                              hint: Text('Ubah Status'),
                              isExpanded: true,
                              dropdownColor: Colors.white,
                              style: TextStyle(color: darkBlueColor),
                              items: [
                                DropdownMenuItem<String>(
                                  value: currentStatus,
                                  enabled: false,
                                  child: Text(
                                    currentStatus,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                ...statusList.map(
                                  (value) => DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  ),
                                ),
                              ],
                              onChanged: (String? newValue) {
                                if (newValue != null &&
                                    newValue != currentStatus) {
                                  setState(() {
                                    _selectedStatus[order.id] = newValue;
                                  });
                                  _updateStatus(order.id, newValue);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
