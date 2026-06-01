class ReviewModel {
  final int id;
  final int rating;
  final String komentar;
  final String namaPengulas;

  ReviewModel({
    required this.id,
    required this.rating,
    required this.komentar,
    required this.namaPengulas,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    // Membongkar data nested JSON 'User' -> 'nama_lengkap' dari backend
    final userData = json['User'] ?? {};
    return ReviewModel(
      id: json['id'],
      rating: json['rating'],
      komentar: json['komentar'],
      namaPengulas: userData['nama_lengkap'] ?? 'Konsumen Anonim',
    );
  }
}