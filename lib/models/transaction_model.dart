class TransactionModel {
  final int id;
  final int jumlah;
  final int totalHarga;
  final String status;
  final int productId;

  TransactionModel({
    required this.id,
    required this.jumlah,
    required this.totalHarga,
    required this.status,
    required this.productId,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      jumlah: json['jumlah'],
      totalHarga: json['total_harga'],
      status: json['status'],
      productId: json['ProductId'],
    );
  }
}