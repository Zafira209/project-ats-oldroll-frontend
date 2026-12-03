
class Product {
  final int idProduct;
  final int idCategory;
  final String namaKategori;
  final String namaProduk;
  final String deskripsi;
  final double harga;
  final int stok;
  final String kondisi;
  final String? gambar;

  Product({
    required this.idProduct,
    required this.idCategory,
    required this.namaKategori,
    required this.namaProduk,
    required this.deskripsi,
    required this.harga,
    required this.stok,
    required this.kondisi,
    this.gambar,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      idProduct: int.tryParse(
            json['id_product']?.toString() ?? '',
          ) ??
          0,

      idCategory: int.tryParse(
            json['id_category']?.toString() ?? '',
          ) ??
          0,

      namaKategori: json['nama_kategori']?.toString() ?? '',
      namaProduk: json['nama_produk']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',

      harga: double.tryParse(
            json['harga']?.toString() ?? '',
          ) ??
          0.0,

      stok: int.tryParse(
            json['stok']?.toString() ?? '',
          ) ??
          0,

      kondisi: json['kondisi']?.toString() ?? '',
      gambar: json['gambar']?.toString(),
    );
  }
}
