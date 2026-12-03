
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../services/api_service.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  static const green = Color(0xFF203D30);
  static const cream = Color(0xFFF5EBDD);
  static const sage = Color(0xFF849078);

  bool isLoading = true;
  List orders = [];

  final statuses = [
    'Pending',
    'Diproses',
    'Dikirim',
    'Selesai',
    'Dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.get('/api/orders');

      if (!mounted) return;

      setState(() {
        orders = result['data'] ?? [];
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil pesanan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> updateStatus(int id, String status) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiService.baseUrl}/api/orders/$id/status'),
        headers: ApiService.headers,
        body: jsonEncode({
          'status_pesanan': status,
        }),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Status berhasil diperbarui',
            ),
          ),
        );

        await loadOrders();
      } else {
        throw Exception(
          result['message'] ?? 'Gagal mengubah status',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  String formatRupiah(dynamic value) {
    final number = double.tryParse(value.toString()) ?? 0;

    return 'Rp ${number.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green;
      case 'Dibatalkan':
        return Colors.red;
      case 'Dikirim':
        return Colors.blue;
      case 'Diproses':
        return Colors.orange;
      default:
        return sage;
    }
  }

  void showPaymentProof(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Customer belum mengunggah bukti pembayaran'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Payment Proof',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Text('Gambar gagal dimuat');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: green),
        title: Text(
          'Customer Orders',
          style: GoogleFonts.nunitoSans(
            color: green,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: loadOrders,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: green),
            )
          : orders.isEmpty
              ? const Center(
                  child: Text('Belum ada pesanan.'),
                )
              : RefreshIndicator(
                  color: green,
                  onRefresh: loadOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(18),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];

                      final id = int.parse(
                        order['id_order'].toString(),
                      );

                      final status =
                          order['status_pesanan']?.toString() ??
                          'Pending';

                      final payment =
                          order['metode_pembayaran']?.toString() ??
                          '-';

                      final proof =
                          order['bukti_pembayaran']?.toString();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFE8D9C5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Order #$id',
                                  style: GoogleFonts.nunitoSans(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: green,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor(status)
                                        .withValues(alpha: 0.12),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      color: statusColor(status),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Divider(height: 24),

                            detailText(
                              'Customer',
                              order['nama']?.toString() ?? '-',
                            ),

                            detailText(
                              'Email',
                              order['email']?.toString() ?? '-',
                            ),

                            detailText(
                              'Address',
                              order['alamat_pengiriman']?.toString() ?? '-',
                            ),

                            detailText(
                              'Payment',
                              payment,
                            ),

                            detailText(
                              'Total Payment',
                              formatRupiah(order['total_harga'] ?? 0),
                            ),

                            const SizedBox(height: 12),

                            OutlinedButton.icon(
                              onPressed: () {
                                showPaymentProof(proof);
                              },
                              icon: const Icon(Icons.image_outlined),
                              label: const Text('View Payment Proof'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: green,
                              ),
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Update Order Status',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: green,
                              ),
                            ),

                            const SizedBox(height: 8),

                            DropdownButtonFormField<String>(
                              value: statuses.contains(status)
                                  ? status
                                  : 'Pending',
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: cream,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              items: statuses.map((item) {
                                return DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                );
                              }).toList(),
                              onChanged: status == 'Dibatalkan'
                                  ? null
                                  : (value) {
                                      if (value != null &&
                                          value != status) {
                                        updateStatus(id, value);
                                      }
                                    },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget detailText(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: const TextStyle(
                color: sage,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: green,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
