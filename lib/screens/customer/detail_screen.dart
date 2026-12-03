
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/product.dart';
import '../../services/cart_service.dart';

class DetailScreen extends StatelessWidget {
  final Product product;

  const DetailScreen({
    super.key,
    required this.product,
  });

  static const Color cream = Color(0xFFF5EBDD);
  static const Color green = Color(0xFF203D30);
  static const Color sage = Color(0xFF849078);
  static const Color beige = Color(0xFFD9B98C);

  String formatPrice(double price) {
    final number = price.toStringAsFixed(0);

    return 'Rp ${number.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  void addToCart(BuildContext context) {
    if (product.stok <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk sedang habis.'),
        ),
      );
      return;
    }

    CartService.addToCart(product);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Produk berhasil ditambahkan ke keranjang.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: green,
        elevation: 0,
        title: Text(
          'Product Details',
          style: GoogleFonts.nunitoSans(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/cart');
            },
            icon: const Icon(
              Icons.shopping_bag_outlined,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PRODUCT IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: double.infinity,
                    height: 300,
                    color: const Color(0xFFECE3D5),
                    child: product.gambar != null &&
                            product.gambar!.isNotEmpty
                        ? Image.network(
                            product.gambar!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.camera_alt_rounded,
                                size: 80,
                                color: sage,
                              );
                            },
                          )
                        : const Icon(
                            Icons.camera_alt_rounded,
                            size: 80,
                            color: sage,
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // CATEGORY
                Text(
                  product.namaKategori,
                  style: GoogleFonts.nunitoSans(
                    fontSize: 13,
                    color: sage,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                // PRODUCT NAME
                Text(
                  product.namaProduk,
                  style: GoogleFonts.nunitoSans(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),

                const SizedBox(height: 8),

                // PRICE
                Text(
                  formatPrice(product.harga),
                  style: GoogleFonts.nunitoSans(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),

                const SizedBox(height: 20),

                // CONDITION AND STOCK
                Row(
                  children: [
                    infoBox(
                      'Condition',
                      product.kondisi,
                      Icons.camera_alt_outlined,
                    ),
                    const SizedBox(width: 12),
                    infoBox(
                      'Stock',
                      '${product.stok} items',
                      Icons.inventory_2_outlined,
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // DESCRIPTION
                Text(
                  'Description',
                  style: GoogleFonts.nunitoSans(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  product.deskripsi.isNotEmpty
                      ? product.deskripsi
                      : 'Belum ada deskripsi produk.',
                  style: GoogleFonts.nunitoSans(
                    fontSize: 14,
                    height: 1.7,
                    color: const Color(0xFF555548),
                  ),
                ),

                const SizedBox(height: 30),

                // ADD TO CART BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      addToCart(context);
                    },
                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                    ),
                    label: Text(
                      'Add to Cart',
                      style: GoogleFonts.nunitoSans(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // BACK BUTTON
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: green,
                      side: const BorderSide(color: green),
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Back to Collection',
                      style: GoogleFonts.nunitoSans(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget infoBox(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: beige.withOpacity(0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: sage,
              size: 20,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.nunitoSans(
                fontSize: 12,
                color: sage,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.nunitoSans(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
