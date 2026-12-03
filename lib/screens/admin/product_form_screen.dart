
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../../models/product.dart';
import '../../services/api_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({
    super.key,
    this.product,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  static const green = Color(0xFF203D30);
  static const cream = Color(0xFFF5EBDD);
  static const sage = Color(0xFF849078);

  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();

  final picker = ImagePicker();

  List<dynamic> categories = [];

  int? selectedCategory;
  String selectedCondition = 'Good';

  XFile? selectedImage;

  bool isLoading = false;
  bool isSaving = false;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final product = widget.product!;

      namaController.text = product.namaProduk;
      deskripsiController.text = product.deskripsi;
      hargaController.text = product.harga.toStringAsFixed(0);
      stokController.text = product.stok.toString();

      selectedCategory = product.idCategory;
      selectedCondition = product.kondisi;
    }

    loadCategories();
  }

  @override
  void dispose() {
    namaController.dispose();
    deskripsiController.dispose();
    hargaController.dispose();
    stokController.dispose();
    super.dispose();
  }

  // LOAD CATEGORY
  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.get('/api/categories');

      if (!mounted) return;

      final data = result['data'];

      if (data is! List) {
        throw Exception('Format data kategori tidak valid');
      }

      setState(() {
        categories = data;

        if (categories.isNotEmpty &&
            !categories.any(
              (item) =>
                  int.tryParse(item['id_category'].toString()) ==
                  selectedCategory,
            )) {
          selectedCategory =
              int.tryParse(categories[0]['id_category'].toString());
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil kategori: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // CHOOSE IMAGE
  Future<void> chooseImage() async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $e'),
        ),
      );
    }
  }

  // PARSE SERVER RESPONSE
  Map<String, dynamic> parseResponse(String body) {
    try {
      final decoded = jsonDecode(body);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      throw Exception('Format respons server tidak valid');
    } catch (_) {
      throw Exception(
        'Server mengirim respons bukan JSON. '
        'Periksa endpoint dan terminal backend.',
      );
    }
  }

  // SAVE PRODUCT
  Future<void> saveProduct() async {
    final nama = namaController.text.trim();
    final deskripsi = deskripsiController.text.trim();
    final harga = hargaController.text.trim();
    final stok = stokController.text.trim();

    if (nama.isEmpty ||
        deskripsi.isEmpty ||
        harga.isEmpty ||
        stok.isEmpty ||
        selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi semua data produk!'),
        ),
      );
      return;
    }

    final hargaNumber = double.tryParse(harga);
    final stokNumber = int.tryParse(stok);

    if (hargaNumber == null ||
        stokNumber == null ||
        hargaNumber < 0 ||
        stokNumber < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga atau stok tidak valid!'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final product = widget.product;

      final uri = Uri.parse(
        '${ApiService.baseUrl}/api/products'
        '${isEditing ? '/${product!.idProduct}' : ''}',
      );

      final request = http.MultipartRequest(
        isEditing ? 'PUT' : 'POST',
        uri,
      );

      request.headers['Accept'] = 'application/json';

      if (ApiService.token != null) {
        request.headers['Authorization'] =
            'Bearer ${ApiService.token}';
      }

      request.fields['id_category'] = selectedCategory.toString();
      request.fields['nama_produk'] = nama;
      request.fields['deskripsi'] = deskripsi;
      request.fields['harga'] = hargaNumber.toString();
      request.fields['stok'] = stokNumber.toString();
      request.fields['kondisi'] = selectedCondition;

      if (selectedImage != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'gambar',
            await selectedImage!.readAsBytes(),
            filename: selectedImage!.name,
          ),
        );
      }

      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(
        streamedResponse,
      );

      final result = parseResponse(response.body);

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  'Produk berhasil disimpan',
            ),
          ),
        );

        Navigator.pop(context, true);
      } else {
        throw Exception(
          result['message']?.toString() ??
              'Gagal menyimpan produk. HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: green),
        title: Text(
          isEditing ? 'Edit Product' : 'Add Product',
          style: GoogleFonts.nunitoSans(
            color: green,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: green,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 550,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Product Information',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Product Image',
                        style: labelStyle,
                      ),

                      const SizedBox(height: 8),

                      GestureDetector(
                        onTap: chooseImage,
                        child: Container(
                          width: double.infinity,
                          height: 190,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFE8D9C5),
                            ),
                          ),
                          child: selectedImage != null
                              ? FutureBuilder<Uint8List>(
                                  future: selectedImage!.readAsBytes(),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    }

                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.memory(
                                        snapshot.data!,
                                        fit: BoxFit.contain,
                                      ),
                                    );
                                  },
                                )
                              : isEditing &&
                                      product!.gambar != null &&
                                      product.gambar!.isNotEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        product.gambar!,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) {
                                          return imagePlaceholder();
                                        },
                                      ),
                                    )
                                  : imagePlaceholder(),
                        ),
                      ),

                      label('Product Name'),
                      textField(
                        namaController,
                        'Enter product name',
                      ),

                      label('Category'),
                      DropdownButtonFormField<int>(
                        value: selectedCategory,
                        isExpanded: true,
                        decoration: inputDecoration('Select category'),
                        items: categories.map((category) {
                          return DropdownMenuItem<int>(
                            value: int.tryParse(
                              category['id_category'].toString(),
                            ),
                            child: Text(
                              category['nama_kategori'].toString(),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCategory = value;
                          });
                        },
                      ),

                      label('Description'),
                      textField(
                        deskripsiController,
                        'Enter product description',
                        maxLines: 4,
                      ),

                      label('Price (Rp)'),
                      textField(
                        hargaController,
                        'Example: 750000',
                        keyboardType: TextInputType.number,
                      ),

                      label('Stock'),
                      textField(
                        stokController,
                        'Enter stock quantity',
                        keyboardType: TextInputType.number,
                      ),

                      label('Condition'),
                      DropdownButtonFormField<String>(
                        value: selectedCondition,
                        decoration: inputDecoration('Select condition'),
                        items: const [
                          DropdownMenuItem(
                            value: 'New',
                            child: Text('New'),
                          ),
                          DropdownMenuItem(
                            value: 'Like New',
                            child: Text('Like New'),
                          ),
                          DropdownMenuItem(
                            value: 'Good',
                            child: Text('Good'),
                          ),
                          DropdownMenuItem(
                            value: 'Fair',
                            child: Text('Fair'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedCondition = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : saveProduct,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: cream,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isSaving
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  isEditing
                                      ? 'Save Changes'
                                      : 'Add Product',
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
              ),
            ),
    );
  }

  // IMAGE PLACEHOLDER
  Widget imagePlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo_outlined,
          size: 40,
          color: sage,
        ),
        SizedBox(height: 10),
        Text(
          'Tap to select product image',
          style: TextStyle(color: sage),
        ),
      ],
    );
  }

  // LABEL STYLE
  TextStyle get labelStyle {
    return GoogleFonts.nunitoSans(
      color: green,
      fontWeight: FontWeight.w700,
      fontSize: 13,
    );
  }

  Widget label(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 18,
        bottom: 8,
      ),
      child: Text(
        text,
        style: labelStyle,
      ),
    );
  }

  // TEXT FIELD
  Widget textField(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: inputDecoration(hint),
    );
  }

  // INPUT DECORATION
  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Color(0xFFE8D9C5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Color(0xFFE8D9C5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: green,
          width: 1.5,
        ),
      ),
    );
  }
}
