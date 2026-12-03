
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/cart_service.dart';
import '../../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final alamatController = TextEditingController();

  String metodePembayaran = 'Transfer';
  bool isLoading = false;

  static const green = Color(0xFF203D30);
  static const cream = Color(0xFFF5EBDD);
  static const sage = Color(0xFF849078);

  String formatRupiah(double price) {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  Future<void> submitOrder() async {
    if (alamatController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat pengiriman wajib diisi')),
      );
      return;
    }

    if (CartService.items.value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang masih kosong')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final items = CartService.items.value.map((item) {
        return {
          'id_product': item.product.idProduct,
          'jumlah': item.quantity,
        };
      }).toList();

      final result = await ApiService.createOrder(
        alamatPengiriman: alamatController.text.trim(),
        metodePembayaran: metodePembayaran,
        items: items,
      );

      if (!mounted) return;

      CartService.clearCart();

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: cream,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            icon: const Icon(
              Icons.check_circle_outline,
              color: green,
              size: 55,
            ),
            title: Text(
              'Order Successful!',
              style: GoogleFonts.nunitoSans(
                color: green,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              'Your order #${result['id_order']} has been placed successfully.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunitoSans(color: sage),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: cream,
                  ),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/home',
                      (route) => false,
                    );
                  },
                  child: const Text('Back to Home'),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat pesanan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = CartService.items.value;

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
          'Checkout',
          style: GoogleFonts.nunitoSans(
            color: green,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Shipping Address',
              style: GoogleFonts.nunitoSans(
                color: green,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: alamatController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter your full address...',
                filled: true,
                fillColor: Colors.white,
                hintStyle: GoogleFonts.nunitoSans(color: sage),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Payment Method',
              style: GoogleFonts.nunitoSans(
                color: green,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            paymentOption(
              title: 'Bank Transfer',
              subtitle: 'Pay through bank transfer',
              value: 'Transfer',
              icon: Icons.account_balance,
            ),
            const SizedBox(height: 10),
            paymentOption(
              title: 'Cash on Delivery',
              subtitle: 'Pay when your order arrives',
              value: 'COD',
              icon: Icons.payments_outlined,
            ),

            const SizedBox(height: 28),

            Text(
              'Order Summary',
              style: GoogleFonts.nunitoSans(
                color: green,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  ...items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.product.namaProduk} x${item.quantity}',
                              style: GoogleFonts.nunitoSans(
                                color: green,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            formatRupiah(item.subtotal),
                            style: GoogleFonts.nunitoSans(
                              color: green,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const Divider(color: cream),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Payment',
                        style: GoogleFonts.nunitoSans(
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        formatRupiah(CartService.total),
                        style: GoogleFonts.nunitoSans(
                          color: green,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: cream,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: cream)
                    : Text(
                        'Place Order',
                        style: GoogleFonts.nunitoSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget paymentOption({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
  }) {
    final selected = metodePembayaran == value;

    return GestureDetector(
      onTap: () {
        setState(() => metodePembayaran = value);
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? green : const Color(0xFFE8D9C5),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: green, size: 25),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.nunitoSans(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.nunitoSans(
                      color: sage,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: green,
            ),
          ],
        ),
      ),
    );
  }
}
