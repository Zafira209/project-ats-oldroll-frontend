import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/api_service.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  static const green = Color(0xFF203D30);
  static const cream = Color(0xFFF5EBDD);
  static const sage = Color(0xFF849078);

  late Future<List<dynamic>> ordersFuture;

  @override
  void initState() {
    super.initState();
    ordersFuture = getOrders();
  }

  Future<List<dynamic>> getOrders() async {
    final response = await ApiService.get('/api/orders');

    if (response['data'] is List) {
      return response['data'];
    }

    return [];
  }

  Future<void> refreshOrders() async {
    setState(() {
      ordersFuture = getOrders();
    });

    await ordersFuture;
  }

  String formatRupiah(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;

    return 'Rp ${number.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')}';
  }

  String formatDate(dynamic date) {
    if (date == null) return '-';

    final parsedDate = DateTime.tryParse(date.toString());

    if (parsedDate == null) return date.toString();

    final localDate = parsedDate.toLocal();

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${localDate.day} ${months[localDate.month - 1]} ${localDate.year}';
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Diproses':
        return Colors.blue;
      case 'Dikirim':
        return Colors.purple;
      case 'Selesai':
        return Colors.green;
      case 'Dibatalkan':
        return Colors.red;
      default:
        return sage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: green),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Orders',
          style: GoogleFonts.nunitoSans(
            color: green,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: green));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: sage, size: 55),
                    const SizedBox(height: 12),
                    Text(
                      'Failed to load orders',
                      style: GoogleFonts.nunitoSans(
                        color: green,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: refreshOrders,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: cream,
                      ),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 70,
                    color: sage,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'No Orders Yet',
                    style: GoogleFonts.nunitoSans(
                      color: green,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Your orders will appear here.',
                    style: GoogleFonts.nunitoSans(color: sage, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: green,
            onRefresh: refreshOrders,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${orders.length} Orders',
                  style: GoogleFonts.nunitoSans(
                    color: green,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),

                ...orders.map((order) {
                  final status =
                      order['status_pesanan']?.toString() ?? 'Pending';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFE8D9C5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ORDER #${order['id_order']}',
                              style: GoogleFonts.nunitoSans(
                                color: green,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor(status).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: GoogleFonts.nunitoSans(
                                  color: statusColor(status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Divider(color: cream),
                        const SizedBox(height: 8),

                        _infoRow(
                          Icons.calendar_today_outlined,
                          'Order Date',
                          formatDate(order['created_at']),
                        ),

                        const SizedBox(height: 12),

                        _infoRow(
                          Icons.payment_outlined,
                          'Payment',
                          order['metode_pembayaran']?.toString() ?? '-',
                        ),

                        const SizedBox(height: 12),

                        _infoRow(
                          Icons.location_on_outlined,
                          'Shipping Address',
                          order['alamat_pengiriman']?.toString() ?? '-',
                        ),

                        const SizedBox(height: 15),
                        const Divider(color: cream),
                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Payment',
                              style: GoogleFonts.nunitoSans(
                                color: sage,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              formatRupiah(order['total_harga']),
                              style: GoogleFonts.nunitoSans(
                                color: green,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: sage, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.nunitoSans(color: sage, fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.nunitoSans(
                  color: green,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
