
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/product.dart';
import '../../services/api_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const cream = Color(0xFFF5EBDD);
  static const green = Color(0xFF203D30);
  static const sage = Color(0xFF849078);
  static const beige = Color(0xFFD9B98C);

  late Future<List<Product>> productsFuture;

  final searchController = TextEditingController();

  String selectedCategory = 'All';
  String searchText = '';

  @override
  void initState() {
    super.initState();
    productsFuture = loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Mengambil produk dari API
  Future<List<Product>> loadProducts() async {
    final response = await ApiService.getProducts();

    final data = response['data'];

    if (data is! List) {
      return [];
    }

    return data.map<Product>((item) {
      return Product.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // Refresh produk
  Future<void> refreshProducts() async {
    setState(() {
      productsFuture = loadProducts();
    });

    await productsFuture;
  }

  // Format harga
  String formatRupiah(double harga) {
    return 'Rp ${harga.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  // Filter produk
  List<Product> filterProducts(List<Product> products) {
    return products.where((product) {
      final matchSearch = product.namaProduk
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final matchCategory = selectedCategory == 'All' ||
          product.namaKategori == selectedCategory;

      return matchSearch && matchCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: FutureBuilder<List<Product>>(
          future: productsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: green),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: sage,
                      size: 55,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Failed to load products',
                      style: GoogleFonts.nunitoSans(
                        color: green,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: refreshProducts,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }

            final products = snapshot.data ?? [];

            final categories = [
              'All',
              ...products
                  .map((product) => product.namaKategori)
                  .where((category) => category.isNotEmpty)
                  .toSet(),
            ];

            final filteredProducts = filterProducts(products);

            return RefreshIndicator(
              color: green,
              onRefresh: refreshProducts,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                children: [
                  // HEADER
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Oldroll',
                            style: GoogleFonts.dancingScript(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: green,
                            ),
                          ),
                          Text(
                            'Vintage Camera Store',
                            style: GoogleFonts.nunitoSans(
                              fontSize: 11,
                              color: sage,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // HERO
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: green,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CAPTURE YOUR MOMENTS',
                          style: GoogleFonts.nunitoSans(
                            color: beige,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'A Little Vintage,\na Lot of Memories.',
                          style: GoogleFonts.playfairDisplay(
                            color: cream,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Find your favorite digital camera at Oldroll.',
                          style: GoogleFonts.nunitoSans(
                            color: cream,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // SEARCH
                  TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search your camera...',
                      hintStyle: GoogleFonts.nunitoSans(
                        color: sage,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: sage,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // CATEGORIES
                  Text(
                    'Categories',
                    style: GoogleFonts.nunitoSans(
                      color: green,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 9),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected =
                            selectedCategory == category;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 17,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? green : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              category,
                              style: GoogleFonts.nunitoSans(
                                color: isSelected ? cream : green,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 25),

                  // OUR COLLECTION
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Our Collection',
                        style: GoogleFonts.nunitoSans(
                          color: green,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${filteredProducts.length} Products',
                        style: GoogleFonts.nunitoSans(
                          color: sage,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (filteredProducts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 45,
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.camera_alt_outlined,
                            size: 55,
                            color: sage,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No products found',
                            style: GoogleFonts.nunitoSans(
                              color: green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredProducts.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 13,
                        mainAxisSpacing: 15,
                        childAspectRatio: 0.67,
                      ),
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];

                        return productCard(product);
                      },
                    ),

                  const SizedBox(height: 25),

                  Center(
                    child: Text(
                      '© Oldroll Vintage Camera Store',
                      style: GoogleFonts.nunitoSans(
                        color: sage,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // PRODUCT CARD
  Widget productCard(Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(
              product: product,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color(0xFFF0E8DA),
                child: product.gambar != null &&
                        product.gambar!.isNotEmpty
                    ? Image.network(
                        product.gambar!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.camera_alt_outlined,
                            color: sage,
                            size: 45,
                          );
                        },
                      )
                    : const Icon(
                        Icons.camera_alt_outlined,
                        color: sage,
                        size: 45,
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.namaKategori,
                    style: GoogleFonts.nunitoSans(
                      color: sage,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.namaProduk,
                    style: GoogleFonts.nunitoSans(
                      color: green,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product.kondisi,
                    style: GoogleFonts.nunitoSans(
                      color: sage,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    formatRupiah(product.harga),
                    style: GoogleFonts.nunitoSans(
                      color: green,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
