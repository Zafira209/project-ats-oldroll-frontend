
import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../services/api_service.dart';
import 'product_form_screen.dart';
import 'admin_order_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  late Future<List<Product>> productsFuture;

  static const Color cream = Color(0xFFF5EBDD);
  static const Color darkGreen = Color(0xFF203D30);
  static const Color sage = Color(0xFF849078);

  @override
  void initState() {
    super.initState();
    productsFuture = loadProducts();
  }

  Future<List<Product>> loadProducts() async {
    final result = await ApiService.get('/api/products');

    final data = result['data'];

    if (data is! List) {
      return [];
    }

    return data.map<Product>((item) {
      return Product.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<void> refreshProducts() async {
    setState(() {
      productsFuture = loadProducts();
    });

    await productsFuture;
  }

  Future<void> openProductForm({Product? product}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormScreen(
          product: product,
        ),
      ),
    );

    if (!mounted) return;
    refreshProducts();
  }

  Future<void> openOrders() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminOrderScreen(),
      ),
    );
  }

  Future<void> deleteProduct(Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text(
          'Yakin ingin menghapus ${product.namaProduk}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final response = await ApiService.delete(
        '/api/products/${product.idProduct}',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ??
                'Produk berhasil dihapus',
          ),
        ),
      );

      refreshProducts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus produk: $e')),
      );
    }
  }

  Future<void> logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  String formatRupiah(double harga) {
    final value = harga.toStringAsFixed(0);
    final formatted = value.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp $formatted';
  }

  Widget summaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: sage, size: 27),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: darkGreen,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget productImage(Product product) {
    if (product.gambar == null || product.gambar!.isEmpty) {
      return Container(
        width: 75,
        height: 75,
        color: cream,
        child: const Icon(
          Icons.camera_alt,
          color: darkGreen,
          size: 30,
        ),
      );
    }

    return Image.network(
      product.gambar!,
      width: 75,
      height: 75,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 75,
          height: 75,
          color: cream,
          child: const Icon(
            Icons.broken_image,
            color: darkGreen,
          ),
        );
      },
    );
  }

  Widget productCard(Product product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: productImage(product),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.namaProduk,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatRupiah(product.harga),
                  style: const TextStyle(
                    color: sage,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Stok: ${product.stok}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () => openProductForm(product: product),
            icon: const Icon(
              Icons.edit_outlined,
              color: darkGreen,
            ),
          ),

          IconButton(
            onPressed: () => deleteProduct(product),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        title: const Text(
          'Oldroll Admin',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(
              Icons.logout,
              color: darkGreen,
            ),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: FutureBuilder<List<Product>>(
        future: productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: darkGreen,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal memuat produk',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: refreshProducts,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final products = snapshot.data ?? [];

          final totalStock = products.fold<int>(
            0,
            (total, product) => total + product.stok,
          );

          return RefreshIndicator(
            onRefresh: refreshProducts,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Kelola produk toko Oldroll kamu.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: summaryCard(
                        title: 'Total Produk',
                        value: '${products.length}',
                        icon: Icons.camera_alt_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: summaryCard(
                        title: 'Total Stok',
                        value: '$totalStock',
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: openOrders,
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Kelola Pesanan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => openProductForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Produk'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: sage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Produk Saya',
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (products.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(25),
                    child: Center(
                      child: Text(
                        'Belum ada produk.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  )
                else
                  ...products.map(
                    (product) => productCard(product),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
