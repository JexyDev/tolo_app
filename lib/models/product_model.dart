class ProductModel {
  final int id;
  final String namaProduk;
  final int harga;
  final int stok;

  ProductModel({
    required this.id,
    required this.namaProduk,
    required this.harga,
    required this.stok,
  });

  // Getter untuk menampilkan harga dengan format pemisah ribuan Rupiah (contoh: 15.000)
  String get formattedHarga {
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return harga.toString().replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      namaProduk: json['nama_produk'],
      harga: json['harga'],
      stok: json['stok'],
    );
  }
}
